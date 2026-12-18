/// Verified Nepal helplines. Do NOT add numbers without an official source.
/// Sources (checked Dec 2026):
///  - Ncell emergency list: https://www.ncell.com.np/en/individual/emergency-services-information
///  - National Women Commission: https://nwc.gov.np/en
///  - Ministry of Women, Children & Senior Citizens statement (Republica)
class Helpline {
  final String number;
  final String en;
  final String ne;
  final String source;
  const Helpline(this.number, this.en, this.ne, this.source);
}

const _ncell = 'https://www.ncell.com.np/en/individual/emergency-services-information';
const _nwc = 'https://nwc.gov.np/en';

const List<Helpline> nepalHelplines = [
  Helpline('100', 'Nepal Police', 'नेपाल प्रहरी', _ncell),
  Helpline('1145', 'Women Helpline "Khabar Garaun" (24/7, free)',
      'महिला हेल्पलाइन "खबर गरौं" (२४ घण्टा, निःशुल्क)', _nwc),
  Helpline('1098', 'Child Helpline', 'बाल हेल्पलाइन', _ncell),
  Helpline('104', 'Missing Child Response', 'हराएका बालबालिका खोजी', _ncell),
  Helpline('102', 'Ambulance', 'एम्बुलेन्स', _ncell),
  Helpline('103', 'Traffic Police', 'ट्राफिक प्रहरी', _ncell),
  Helpline('101', 'Fire', 'दमकल', _ncell),
];

class WelfareTopic {
  final String titleEn, titleNe, bodyEn, bodyNe;
  final String? link;
  const WelfareTopic(this.titleEn, this.titleNe, this.bodyEn, this.bodyNe, [this.link]);
}

const List<WelfareTopic> welfareTopics = [
  WelfareTopic(
    'Report violence or harassment',
    'हिंसा वा दुर्व्यवहारको उजुरी',
    'Call 1145 (National Women Commission, 24/7, free) or file an online complaint. '
        'For immediate danger call Police 100.',
    '११४५ मा फोन गर्नुहोस् (राष्ट्रिय महिला आयोग, २४ घण्टा, निःशुल्क) वा अनलाइन उजुरी दिनुहोस्। '
        'तत्काल खतरामा प्रहरी १०० मा फोन गर्नुहोस्।',
    'https://nwc.gov.np/en',
  ),
  WelfareTopic(
    'Free legal aid',
    'निःशुल्क कानुनी सहायता',
    'Helpline 1145 connects survivors to free legal counselling, court representation and mediation.',
    '११४५ हेल्पलाइनले निःशुल्क कानुनी परामर्श, अदालतमा प्रतिनिधित्व र मेलमिलाप सेवामा जोड्छ।',
    'https://nwc.gov.np/en',
  ),
  WelfareTopic(
    'Health & one-stop crisis centres (OCMC)',
    'स्वास्थ्य र एकद्वार संकट व्यवस्थापन केन्द्र (OCMC)',
    'District hospital OCMCs give free treatment and referral to survivors of gender-based violence.',
    'जिल्ला अस्पतालका OCMC ले लैङ्गिक हिंसा पीडितलाई निःशुल्क उपचार र सिफारिस सेवा दिन्छन्।',
  ),
  WelfareTopic(
    'Counselling & emotional support',
    'परामर्श र मनोसामाजिक सहयोग',
    '1145 also provides psychosocial counselling and shelter referrals. You are not alone.',
    '११४५ ले मनोसामाजिक परामर्श र सुरक्षित आवासमा पनि जोड्छ। तपाईं एक्लो हुनुहुन्न।',
  ),
  WelfareTopic(
    'Safe travel tips',
    'सुरक्षित यात्रा सुझाव',
    'Share live location before travelling at night, note the vehicle number, sit near other women, '
        'and keep GPVC protection mode on.',
    'राति यात्रा गर्दा लाइभ लोकेसन सेयर गर्नुहोस्, गाडीको नम्बर टिप्नुहोस्, अरू महिलाको नजिक बस्नुहोस्, '
        'र GPVC सुरक्षा मोड खुला राख्नुहोस्।',
  ),
  WelfareTopic(
    'Your rights',
    'तपाईंका अधिकार',
    'Domestic violence, sexual harassment at work and stalking are crimes in Nepal. '
        'Police must register your complaint.',
    'घरेलु हिंसा, कार्यस्थलमा यौन दुर्व्यवहार र पिछा गर्नु नेपालमा अपराध हुन्। '
        'प्रहरीले तपाईंको उजुरी दर्ता गर्नुपर्छ।',
  ),
];
