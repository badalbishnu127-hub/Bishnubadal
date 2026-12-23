/** Localized push / inbox notification texts (English + Nepali). */
export type Lang = 'en' | 'ne';

export interface LocalizedText {
  en: string;
  ne: string;
}

const conditionLabel: Record<string, LocalizedText> = {
  critical: { en: 'CRITICAL', ne: 'गम्भीर' },
  medium: { en: 'URGENT', ne: 'जरुरी' },
  normal: { en: 'Normal', ne: 'सामान्य' },
};

export const messages = {
  newRequest: (condition: string, distanceKm: number, caseType = 'medical', injuredCount = 1) => {
    const accident = caseType === 'accident';
    const injured = accident && injuredCount > 1 ? { en: ` · ${injuredCount} injured`, ne: ` · ${injuredCount} जना घाइते` } : { en: '', ne: '' };
    return {
      title: {
        en:
          (condition === 'critical'
            ? accident ? '🚨 CRITICAL accident request' : '🚨 CRITICAL emergency request'
            : `New ${conditionLabel[condition]?.en ?? ''} ${accident ? 'accident' : 'ambulance'} request`) + injured.en,
        ne:
          (condition === 'critical'
            ? accident ? '🚨 गम्भीर दुर्घटना अनुरोध' : '🚨 गम्भीर आपतकालीन अनुरोध'
            : `नयाँ ${conditionLabel[condition]?.ne ?? ''} ${accident ? 'दुर्घटना' : 'एम्बुलेन्स'} अनुरोध`) + injured.ne,
      },
      body: {
        en: `Patient about ${distanceKm.toFixed(1)} km away. Open AMBULINK to accept.`,
        ne: `बिरामी करिब ${distanceKm.toFixed(1)} कि.मी. टाढा। स्वीकार गर्न AMBULINK खोल्नुहोस्।`,
      },
    };
  },
  newRide: (vehicle: string, distanceKm: number, fare: number | null) => ({
    title: {
      en: vehicle === 'bike' ? '🏍️ New bike ride request' : '🚕 New car ride request',
      ne: vehicle === 'bike' ? '🏍️ नयाँ बाइक राइड अनुरोध' : '🚕 नयाँ कार राइड अनुरोध',
    },
    body: {
      en: `Passenger about ${distanceKm.toFixed(1)} km away${fare ? ` · about Rs ${fare}` : ''}. Open AMBULINK to accept.`,
      ne: `यात्री करिब ${distanceKm.toFixed(1)} कि.मी. टाढा${fare ? ` · करिब रु ${fare}` : ''}। स्वीकार गर्न AMBULINK खोल्नुहोस्।`,
    },
  }),
  newDelivery: (vehicle: string, distanceKm: number, fare: number | null, size: string) => ({
    title: {
      en: `📦 New ${vehicle} delivery (${size} parcel)`,
      ne: `📦 नयाँ ${vehicle === 'bike' ? 'बाइक' : 'कार'} डेलिभरी (${size === 'small' ? 'सानो' : size === 'medium' ? 'मध्यम' : 'ठूलो'} पार्सल)`,
    },
    body: {
      en: `Pickup about ${distanceKm.toFixed(1)} km away${fare ? ` · about Rs ${fare}` : ''}. Open AMBULINK to accept.`,
      ne: `पिकअप करिब ${distanceKm.toFixed(1)} कि.मी. टाढा${fare ? ` · करिब रु ${fare}` : ''}। स्वीकार गर्न AMBULINK खोल्नुहोस्।`,
    },
  }),
  deliveryAccepted: (driverName: string, eta: number | null) => ({
    title: { en: 'Delivery accepted', ne: 'डेलिभरी स्वीकार भयो' },
    body: {
      en: `${driverName} is coming to collect your parcel${eta ? ` in about ${eta} min` : ''}.`,
      ne: `${driverName} तपाईंको पार्सल लिन आउँदै हुनुहुन्छ${eta ? ` (करिब ${eta} मिनेट)` : ''}।`,
    },
  }),
  deliveryStatus: (status: string) => {
    const map: Record<string, LocalizedText> = {
      on_the_way: { en: 'Your courier is on the way to the pickup.', ne: 'कुरियर पिकअप स्थानतर्फ आउँदै हुनुहुन्छ।' },
      arrived: { en: 'Your courier has arrived to collect the parcel.', ne: 'कुरियर पार्सल लिन आइपुग्नुभयो।' },
      picked_up: { en: 'Parcel collected. On the way to the receiver.', ne: 'पार्सल लिइयो। प्रापकतर्फ जाँदैछ।' },
      completed: { en: 'Parcel delivered. Please rate your courier.', ne: 'पार्सल पुर्‍याइयो। कृपया कुरियरलाई मूल्याङ्कन गर्नुहोस्।' },
    };
    return {
      title: { en: 'Delivery update', ne: 'डेलिभरी अपडेट' },
      body: map[status] ?? { en: `Status: ${status}`, ne: `स्थिति: ${status}` },
    };
  },
  noCourier: () => ({
    title: { en: 'No courier available', ne: 'कुरियर उपलब्ध छैन' },
    body: { en: 'No courier accepted your delivery. Please try again in a few minutes.', ne: 'कुनै कुरियरले डेलिभरी स्वीकार गरेनन्। केही मिनेटपछि फेरि प्रयास गर्नुहोस्।' },
  }),
  courierWithdrew: () => ({
    title: { en: 'Finding another courier', ne: 'अर्को कुरियर खोज्दै' },
    body: { en: 'Your courier could not continue. We are finding another one.', ne: 'तपाईंको कुरियरले जारी राख्न सक्नुभएन। अर्को खोज्दैछौं।' },
  }),
  rideAccepted: (driverName: string, eta: number | null) => ({
    title: { en: 'Ride accepted', ne: 'राइड स्वीकार भयो' },
    body: {
      en: `${driverName} is coming to pick you up${eta ? ` in about ${eta} min` : ''}.`,
      ne: `${driverName} तपाईंलाई लिन आउँदै हुनुहुन्छ${eta ? ` (करिब ${eta} मिनेट)` : ''}।`,
    },
  }),
  rideStatus: (status: string) => {
    const map: Record<string, LocalizedText> = {
      on_the_way: { en: 'Your rider is on the way.', ne: 'तपाईंको चालक बाटोमा हुनुहुन्छ।' },
      arrived: { en: 'Your rider has arrived at the pickup point.', ne: 'चालक पिकअप स्थानमा आइपुग्नुभयो।' },
      picked_up: { en: 'Trip started. Enjoy the ride.', ne: 'यात्रा सुरु भयो। शुभ यात्रा।' },
      completed: { en: 'Trip completed. Please pay the fare in cash and rate your rider.', ne: 'यात्रा सम्पन्न। भाडा नगदमा तिर्नुहोस् र चालकलाई मूल्याङ्कन गर्नुहोस्।' },
    };
    return {
      title: { en: 'Ride update', ne: 'राइड अपडेट' },
      body: map[status] ?? { en: `Status: ${status}`, ne: `स्थिति: ${status}` },
    };
  },
  noRider: () => ({
    title: { en: 'No rider available', ne: 'चालक उपलब्ध छैन' },
    body: { en: 'No rider accepted your request. Please try again in a few minutes.', ne: 'कुनै चालकले अनुरोध स्वीकार गरेनन्। केही मिनेटपछि फेरि प्रयास गर्नुहोस्।' },
  }),
  riderWithdrew: () => ({
    title: { en: 'Finding another rider', ne: 'अर्को चालक खोज्दै' },
    body: { en: 'Your rider could not continue. We are finding another one.', ne: 'तपाईंको चालकले जारी राख्न सक्नुभएन। अर्को खोज्दैछौं।' },
  }),
  requestTaken: () => ({
    title: { en: 'Request no longer available', ne: 'अनुरोध अब उपलब्ध छैन' },
    body: { en: 'Another ambulance has accepted or the request was closed.', ne: 'अर्को एम्बुलेन्सले स्वीकार गर्‍यो वा अनुरोध बन्द भयो।' },
  }),
  driverAccepted: (driverName: string, eta: number | null) => ({
    title: { en: 'Ambulance request accepted', ne: 'एम्बुलेन्स अनुरोध स्वीकार भयो' },
    body: {
      en: `${driverName} accepted your request${eta ? `. Estimated arrival about ${eta} min (approximate)` : ''}.`,
      ne: `${driverName} ले तपाईंको अनुरोध स्वीकार गर्नुभयो${eta ? `। अनुमानित आगमन करिब ${eta} मिनेट` : ''}।`,
    },
  }),
  status: (status: string) => {
    const map: Record<string, LocalizedText> = {
      on_the_way: { en: 'Your ambulance is on the way.', ne: 'तपाईंको एम्बुलेन्स बाटोमा छ।' },
      arrived: { en: 'Your ambulance has arrived at the pickup location.', ne: 'एम्बुलेन्स पिकअप स्थानमा आइपुग्यो।' },
      picked_up: { en: 'Patient picked up. Heading to destination.', ne: 'बिरामी लिइयो। गन्तव्यतर्फ जाँदैछ।' },
      reached_hospital: { en: 'Reached the hospital.', ne: 'अस्पताल पुगियो।' },
      completed: { en: 'Trip completed. Please rate your driver.', ne: 'यात्रा सम्पन्न। कृपया चालकलाई मूल्याङ्कन गर्नुहोस्।' },
    };
    return {
      title: { en: 'Trip update', ne: 'यात्रा अपडेट' },
      body: map[status] ?? { en: `Status: ${status}`, ne: `स्थिति: ${status}` },
    };
  },
  cancelledByPatient: () => ({
    title: { en: 'Booking cancelled', ne: 'बुकिङ रद्द भयो' },
    body: { en: 'The patient cancelled this booking.', ne: 'बिरामीले यो बुकिङ रद्द गर्नुभयो।' },
  }),
  driverWithdrew: () => ({
    title: { en: 'Finding another ambulance', ne: 'अर्को एम्बुलेन्स खोज्दै' },
    body: {
      en: 'Your driver could not continue. We are searching for another ambulance.',
      ne: 'तपाईंको चालकले जारी राख्न सक्नुभएन। अर्को एम्बुलेन्स खोज्दैछौं।',
    },
  }),
  noDriver: () => ({
    title: { en: 'No ambulance available', ne: 'एम्बुलेन्स उपलब्ध छैन' },
    body: {
      en: 'We could not find an available ambulance. If this is an emergency, call 102 immediately.',
      ne: 'उपलब्ध एम्बुलेन्स भेटिएन। आपतकाल हो भने तुरुन्त १०२ मा फोन गर्नुहोस्।',
    },
  }),
  adminAssigned: () => ({
    title: { en: 'Trip assigned to you', ne: 'तपाईंलाई यात्रा तोकियो' },
    body: { en: 'AMBULINK support assigned you a request. Please accept or decline.', ne: 'AMBULINK सहयोगले तपाईंलाई अनुरोध तोक्यो। स्वीकार वा अस्वीकार गर्नुहोस्।' },
  }),
  driverReviewed: (approved: boolean, reason?: string) => ({
    title: approved
      ? { en: 'You are verified ✅', ne: 'तपाईं प्रमाणित हुनुभयो ✅' }
      : { en: 'Verification needs changes', ne: 'प्रमाणीकरणमा सुधार आवश्यक' },
    body: approved
      ? { en: 'You can now go online and receive patient requests.', ne: 'अब तपाईं अनलाइन भएर अनुरोध पाउन सक्नुहुन्छ।' }
      : { en: `Reason: ${reason ?? 'See app for details'}`, ne: `कारण: ${reason ?? 'एपमा हेर्नुहोस्'}` },
  }),
  accountSuspended: () => ({
    title: { en: 'Account suspended', ne: 'खाता निलम्बित' },
    body: { en: 'Your account has been suspended. Contact support.', ne: 'तपाईंको खाता निलम्बित गरिएको छ। सहयोगमा सम्पर्क गर्नुहोस्।' },
  }),
};

type Msg = { title: LocalizedText; body: LocalizedText };

/** Picks the message variant for the booking's service. */
export function byService(service: string, ambulance: () => Msg, ride: () => Msg, delivery: () => Msg): Msg {
  return service === 'delivery' ? delivery() : service === 'ride' ? ride() : ambulance();
}
