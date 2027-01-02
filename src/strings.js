// UI words. Each row: [Nepali, romanized Nepali, Hindi, English]. Other languages are translated from English when chosen.
const W = {
tag:['हात र कुण्डली, एकै ठाउँमा','Haat ra kundali, ekai thau ma','हाथ और कुंडली, एक ही जगह','Your palm and your birth chart, read together'],
home:['गृह','Ghar','होम','Home'], kundali:['कुण्डली','Kundali','कुंडली','Kundali'], hand:['हात','Haat','हाथ','Palm'], reading:['भविष्य','Bhavishya','भविष्य','Future'], me:['म','Ma','मैं','Me'], admin:['एडमिन','Admin','एडमिन','Admin'],
start:['कुण्डली बनाउनुहोस्','Kundali banaunus','कुंडली बनाएँ','Make my kundali'], scan:['हात हेराउनुहोस्','Haat heraunus','हाथ दिखाएँ','Read my palm'],
today:['आजको पञ्चाङ्ग','Aaja ko panchanga','आज का पंचांग','Today’s panchang'], tithi:['तिथि','Tithi','तिथि','Tithi'], nak:['नक्षत्र','Nakshatra','नक्षत्र','Nakshatra'], yoga:['योग','Yoga','योग','Yoga'], karana:['करण','Karana','करण','Karana'], vara:['वार','Bar','वार','Weekday'], rise:['सूर्योदय','Suryodaya','सूर्योदय','Sunrise'], set:['सूर्यास्त','Suryasta','सूर्यास्त','Sunset'], moonin:['चन्द्र राशि','Chandra rashi','चंद्र राशि','Moon sign'],
daily:['आजको मेरो फल','Aaja ko mero fal','आज का मेरा फल','My day today'],
birth:['जन्म विवरण','Janma vivaran','जन्म विवरण','Birth details'], name:['नाम','Naam','नाम','Name'], bs:['वि.सं.','B.S.','वि.सं. (नेपाल)','Nepali date (B.S.)'], ad:['ई.सं.','A.D.','ईस्वी','Gregorian date'], year:['साल','Saal','साल','Year'], month:['महिना','Mahina','महीना','Month'], day:['गते','Gate','दिन','Day'], time:['जन्म समय','Janma samaya','जन्म समय','Birth time'], notime:['समय थाहा छैन','Samaya thaha chhaina','समय पता नहीं','I don’t know the time'], city:['जन्म ठाउँ','Janma thau','जन्म स्थान','Birth place'], cityph:['सहर खोज्नुहोस्, जस्तै Pokhara','Sahar khojnus, jastai Pokhara','शहर खोजें, जैसे Delhi','Search a city, such as Pokhara'], nocity:['सहर भेटिएन? नजिकको ठूलो सहर छान्नुहोस्।','Sahar bhetiena? Najik ko thulo sahar chhannus.','शहर नहीं मिला? पास का बड़ा शहर चुनें।','Can’t find it? Pick the nearest larger town.'], make:['कुण्डली हेर्नुहोस्','Kundali hernus','कुंडली देखें','Show my kundali'], cancel:['रद्द','Radda','रद्द करें','Cancel'],
baddate:['मिति मिलेन। साल, महिना र गते जाँच्नुहोस्।','Miti milena. Saal, mahina ra gate check garnus.','तारीख सही नहीं है। साल, महीना और दिन जाँचें।','That date doesn’t exist. Check the year, month and day.'], badcity:['सूचीबाट सहर छान्नुहोस्।','List bata sahar chhannus.','सूची से शहर चुनें।','Pick a city from the list.'], badtime:['जन्म समय राख्नुहोस्, वा “समय थाहा छैन” छान्नुहोस्।','Janma samaya rakhnus, wa “samaya thaha chhaina” chhannus.','जन्म समय भरें, या “समय पता नहीं” चुनें।','Enter a birth time, or tick that you don’t know it.'],
rashi:['राशि','Rashi','राशि','Moon sign (rashi)'], lagna:['लग्न','Lagna','लग्न','Ascendant (lagna)'], pada:['पाउ','Pau','चरण','pada'], syll:['न्वारनको अक्षर','Nwaran ko akshar','नामाक्षर','Naming syllable'], nowdasha:['अहिलेको दशा','Ahile ko dasha','अभी की दशा','Current dasha'], until:['{x} सम्म','{x} samma','{x} तक','until {x}'], sign:['राशि','Rashi','राशि','Sign'],
notimewarn:['समय नभएकाले लग्न र भाव निकालिएको छैन। चन्द्र राशिबाट भाव गनिएको छ।','Samaya nabhayeko le lagna nikaleko chhaina. Bhav chandra rashi bata ganeko ho.','समय न होने से लग्न नहीं निकाला गया। भाव चंद्र राशि से गिने गए हैं।','Without a birth time there is no ascendant, so houses are counted from the Moon sign.'], moonwarn:['त्यो दिन चन्द्रमाले राशि वा नक्षत्र बदलेको थियो, त्यसैले राशि, नक्षत्र र दशा फरक हुन सक्छ।','Tyo din chandrama le rashi wa nakshatra badleko thiyo, tesaile rashi, nakshatra ra dasha farak huna sakchha.','उस दिन चंद्रमा ने राशि या नक्षत्र बदला था, इसलिए राशि, नक्षत्र और दशा अलग हो सकते हैं।','The Moon changed sign or nakshatra that day, so the sign, nakshatra and dasha may differ.'],
chandra:['चन्द्र','Chandra','चंद्र','Moon'], navamsa:['नवांश','Navamsha','नवांश','Navamsa'], planets:['ग्रह स्थिति','Graha sthiti','ग्रह स्थिति','Planet positions'], graha:['ग्रह','Graha','ग्रह','Planet'], bhav:['भाव','Bhav','भाव','House'], ansha:['अंश','Ansha','अंश','Degree'],
exalted:['उच्च','uchcha','उच्च','exalted'], debilitated:['नीच','nich','नीच','debilitated'], own:['स्वगृही','swagrihi','स्वगृही','own sign'], retro:['वक्री','bakri','वक्री','retrograde'],
dasha:['विंशोत्तरी दशा','Vimshottari dasha','विंशोत्तरी दशा','Vimshottari dasha'], yogs:['योग र विशेष स्थिति','Yog ra bishesh sthiti','योग और विशेष स्थिति','Yogas and special conditions'], manglik:['मङ्गल दोष','Mangal dosh','मंगल दोष','Mangal dosha'], yes:['छ','Chha','है','Yes'], no:['छैन','Chhaina','नहीं','No'], sade:['साढेसाती','Sadhe sati','साढ़ेसाती','Sade sati'], phase:['चरण','Charan','चरण','Phase'], noyog:['मुख्य योग भेटिएन','Mukhya yog bhetiena','मुख्य योग नहीं मिला','No major yoga found'], mangnote:['मङ्गल १, २, ४, ७, ८ वा १२ भावमा भए मङ्गल दोष भनिन्छ। धेरै मानिसमा हुन्छ, र रद्द हुने नियम पनि धेरै छन्।','Mangal 1, 2, 4, 7, 8 wa 12 bhav ma bhaye mangal dosh bhaninchha. Dherai manchhe ma hunchha, ra radda hune niyam pani dherai chhan.','मंगल 1, 2, 4, 7, 8 या 12 भाव में हो तो मंगल दोष कहते हैं। यह बहुत लोगों में होता है, और इसके रद्द होने के नियम भी कई हैं।','Mars in house 1, 2, 4, 7, 8 or 12 is called Mangal dosha. It is very common, and tradition lists many exceptions.'],
edit:['सच्याउनुहोस्','Sachyaunus','बदलें','Edit'], next1:['अब हात हेराउनुहोस्','Aba haat heraunus','अब हाथ दिखाएँ','Now read the palm'],
handh:['हातको फोटो','Haat ko photo','हाथ की फोटो','Palm photo'], handtip:['उज्यालोमा हत्केला पूरै खोलेर, माथिबाट सीधा फोटो खिच्नुहोस्।','Ujyalo ma hatkela purai kholera, mathi bata sidha photo khichnus.','रोशनी में हथेली पूरी खोलकर, ऊपर से सीधी फोटो लें।','Open the hand flat in good light and take the photo from straight above.'], left:['बायाँ हात','Baya haat','बायाँ हाथ','Left hand'], right:['दायाँ हात','Daya haat','दायाँ हाथ','Right hand'], take:['फोटो खिच्नुहोस् वा छान्नुहोस्','Photo khichnus wa chhannus','फोटो लें या चुनें','Take or choose a photo'], retake:['अर्को फोटो','Arko photo','दूसरी फोटो','Another photo'], look:['रेखा हेर्नुहोस्','Rekha hernus','रेखाएँ देखें','Read the lines'], photopriv:['फोटो Claude AI ले एक पटक हेर्छ। एपमा सेभ हुँदैन, रेखाको विवरण मात्र रहन्छ।','Photo Claude AI le ek patak herchha. App ma save hudaina, rekha ko vivaran matra rahanchha.','फोटो Claude AI एक बार देखता है। ऐप में सेव नहीं होती, सिर्फ़ रेखाओं का विवरण रहता है।','Claude AI looks at the photo once. The app does not save it, only the notes on the lines.'], approx:['रेखाको ठाउँ अन्दाजी हो।','Rekha ko thau andaji ho.','रेखाओं की जगह अनुमानित है।','Line positions are approximate.'], nothand:['यो फोटोमा हत्केला चिनिएन।','Yo photo ma hatkela chinena.','इस फोटो में हथेली नहीं पहचानी गई।','No open palm was recognised in this photo.'], poor:['फोटो प्रस्ट छैन, त्यसैले केही रेखा छुटेका हुन सक्छन्।','Photo prasta chhaina, tesaile kehi rekha chhuteko huna sakchha.','फोटो साफ़ नहीं है, इसलिए कुछ रेखाएँ छूट सकती हैं।','The photo is not clear, so some lines may be missing.'], lines:['रेखा','Rekha','रेखाएँ','Lines'], mounts:['पर्वत','Parbat','पर्वत','Mounts'], unseen:['देखिएन','Dekhiena','नहीं दिखी','Not visible'],
life:['जीवन रेखा','Jeevan rekha','जीवन रेखा','Life line'], head:['मस्तिष्क रेखा','Mastishka rekha','मस्तिष्क रेखा','Head line'], heart:['हृदय रेखा','Hridaya rekha','हृदय रेखा','Heart line'], fate:['भाग्य रेखा','Bhagya rekha','भाग्य रेखा','Fate line'], sun:['सूर्य रेखा','Surya rekha','सूर्य रेखा','Sun line'], mercury:['बुध रेखा','Budha rekha','बुध रेखा','Mercury line'], marriage:['विवाह रेखा','Bibaha rekha','विवाह रेखा','Marriage line'],
full:['उठेको','Utheko','उभरा','Raised'], medium:['मध्यम','Madhyam','मध्यम','Medium'], flat:['समथर','Samathar','सपाट','Flat'], unclear:['प्रस्ट छैन','Prasta chhaina','साफ़ नहीं','Unclear'],
comb:['हात र कुण्डली मिलान','Haat ra kundali milan','हाथ और कुंडली का मिलान','Palm and kundali compared'], combnote:['हरेक ग्रहको पर्वत हातमा र स्थिति कुण्डलीमा दाँजिएको।','Harek graha ko parbat haat ma ra sthiti kundali ma dajeko.','हर ग्रह का पर्वत हाथ में और स्थिति कुंडली में।','Each planet’s mount on the hand beside its place in the chart.'], both:['दुवैमा बलियो','Duwai ma baliyo','दोनों में मज़बूत','Strong in both'], bothw:['दुवैमा कमजोर','Duwai ma kamjor','दोनों में कमज़ोर','Weak in both'], mixed:['फरक','Farak','अलग','They differ'], neutral:['सामान्य','Samanya','सामान्य','Neutral'],
all:['पूरा फल','Pura fal','पूरा फल','Full reading'], nature:['स्वभाव','Swabhav','स्वभाव','Nature'], work:['काम र पढाइ','Kaam ra padhai','काम और पढ़ाई','Work and study'], love:['प्रेम र सम्बन्ध','Prem ra sambandha','प्रेम और रिश्ते','Love and relationships'], money:['धन','Dhan','धन','Money'], ahead:['आउने समय','Aaune samaya','आने वाला समय','Time ahead'],
tell:['फल भन्नुहोस्','Fal bhannus','फल बताएँ','Give my reading'], again:['फेरि हेर्नुहोस्','Pheri hernus','फिर से देखें','Read again'], need:['फल हेर्न पहिला कुण्डली बनाउनुहोस् वा हात हेराउनुहोस्।','Fal herna pahila kundali banaunus wa haat heraunus.','फल के लिए पहले कुंडली बनाएँ या हाथ दिखाएँ।','Make a kundali or read a palm first.'], usek:['कुण्डली','Kundali','कुंडली','Kundali'], think:['हेर्दै छ…','Herdai chha…','देख रहा है…','Reading…'], stop:['रोक्नुहोस्','Roknus','रोकें','Stop'], copy:['कपी','Copy','कॉपी','Copy'], copied:['कपी भयो','Copy bhayo','कॉपी हो गया','Copied'],
ask:['ज्योतिषलाई सोध्नुहोस्','Jyotish lai sodhnus','ज्योतिषी से पूछें','Ask a question'], askph:['जस्तै: कुन काममा मेरो रुचि मिल्छ?','Jastai: kun kaam ma mero ruchi milchha?','जैसे: कौन सा काम मुझे जँचेगा?','For example: what kind of work suits me?'], send:['सोध्नुहोस्','Sodhnus','पूछें','Ask'],
disc:['यो परम्परा र मनोरञ्जनका लागि हो। भविष्यको वैज्ञानिक प्रमाण होइन। स्वास्थ्य, कानुन वा पैसाको निर्णय विज्ञसँग गर्नुहोस्।','Yo parampara ra manoranjan ko lagi ho. Bhavishya ko baigyanik praman hoina. Swasthya, kanun wa paisa ko nirnaya bigya sanga garnus.','यह परंपरा और मनोरंजन के लिए है। भविष्य का वैज्ञानिक प्रमाण नहीं है। सेहत, कानून या पैसे के फ़ैसले विशेषज्ञ से पूछकर लें।','This is tradition and entertainment, not scientific proof of the future. Take health, legal or money decisions to an expert.'],
people:['कुण्डलीहरू','Kundali haru','कुंडलियाँ','Saved charts'], add:['नयाँ मानिस थप्नुहोस्','Naya manchhe thapnus','नया व्यक्ति जोड़ें','Add a person'], del:['हटाउनुहोस्','Hataunus','हटाएँ','Delete'], delq:['साँच्चै हटाउने?','Sachchai hataune?','सच में हटाएँ?','Really delete?'], lang:['भाषा','Bhasa','भाषा','Language'], translating:['भाषा तयार हुँदै छ…','Bhasa tayar hudai chha…','भाषा तैयार हो रही है…','Preparing the language…'], acct:['खाता','Khata','खाता','Account'], acctin:['Claude खाताबाट लगइन छ। तपाईंको विवरण तपाईंले मात्र देख्नुहुन्छ।','Claude account bata login chha. Tapai ko vivaran tapai le matra dekhnuhunchha.','Claude खाते से लॉगिन है। आपका विवरण सिर्फ़ आप देखते हैं।','Signed in with your Claude account. Only you can see your details.'], acctout:['विवरण यही फोन/कम्प्युटरमा मात्र सेभ हुन्छ।','Vivaran yehi phone/computer ma matra save hunchha.','विवरण सिर्फ़ इसी फ़ोन/कंप्यूटर में सेव होता है।','Details are saved on this device only.'], wipe:['मेरो सबै विवरण मेट्नुहोस्','Mero sabai vivaran metnus','मेरा सारा विवरण मिटाएँ','Delete all my data'], granth:['आधार र ग्रन्थ','Adhar ra grantha','आधार और ग्रंथ','Sources and tradition'],
g1:['कुण्डली, भाव र विंशोत्तरी दशा: बृहत् पराशर होराशास्त्र र वराहमिहिरको बृहत् जातकको परम्परा।','Kundali, bhav ra Vimshottari dasha: Brihat Parashara Hora Shastra ra Varahamihira ko Brihat Jataka ko parampara.','कुंडली, भाव और विंशोत्तरी दशा: बृहत् पराशर होराशास्त्र और वराहमिहिर के बृहत् जातक की परंपरा।','Chart, houses and Vimshottari dasha: the tradition of Brihat Parashara Hora Shastra and Varahamihira’s Brihat Jataka.'],
g2:['हातका चिन्ह: सामुद्रिक शास्त्र, बृहत् संहिता र गरुड पुराणको सामुद्रिक खण्ड।','Haat ka chinha: Samudrika Shastra, Brihat Samhita ra Garuda Purana ko samudrika khanda.','हाथ के चिह्न: सामुद्रिक शास्त्र, बृहत् संहिता और गरुड़ पुराण का सामुद्रिक खंड।','Hand signs: Samudrika Shastra, Brihat Samhita and the Samudrika section of the Garuda Purana.'],
g3:['पर्वत र ग्रहको जोडी पुराना ग्रन्थमा होइन, पछिको हस्तरेखा परम्परामा पाइन्छ।','Parbat ra graha ko jodi purana grantha ma hoina, pachhi ko hastarekha parampara ma paincha.','पर्वत और ग्रह की जोड़ी पुराने ग्रंथों में नहीं, बाद की हस्तरेखा परंपरा में मिलती है।','Pairing mounts with planets comes from later palmistry, not from the old texts.'],
g4:['गणना: लाहिरी अयनांश, मध्यम राहु, राशि नै भाव, ३६५.२५ दिनको दशा वर्ष। पात्रो अनुसार सीमामा अलिकति फरक पर्न सक्छ।','Ganana: Lahiri ayanamsha, madhyam Rahu, rashi nai bhav, 365.25 din ko dasha barsa. Patro anusar sima ma alikati farak parna sakchha.','गणना: लाहिरी अयनांश, मध्यम राहु, राशि ही भाव, 365.25 दिन का दशा वर्ष। पंचांग के अनुसार सीमा पर थोड़ा फ़र्क़ हो सकता है।','Calculation: Lahiri ayanamsa, mean Rahu, whole-sign houses, 365.25-day dasha years. Printed almanacs may differ slightly near a boundary.'],
report:['यो फल गलत वा नराम्रो छ','Yo fal galat wa naramro chha','यह फल गलत या बुरा है','Report this reading'],
patro:['पात्रो','Patro','पंचांग कैलेंडर','Calendar'], live:['समाचार','Samachar','समाचार','News'], fest:['चाडपर्व','Chadparba','त्योहार','Festivals'], nextfest:['आउने चाडपर्व','Aaune chadparba','आने वाले त्योहार','Coming festivals'], festnote:['तिथि र चाडपर्व काठमाडौंको सूर्योदय अनुसार गणना गरिएको हो। सरकारी बिदा र पात्रोमा फरक हुन सक्छ।','Tithi ra chadparba Kathmandu ko suryodaya anusar ganana gareko ho. Sarkari bida ra patro ma farak huna sakchha.','तिथि और त्योहार काठमांडू के सूर्योदय से गिने गए हैं। सरकारी छुट्टी और पंचांग में फ़र्क़ हो सकता है।','Tithis and festivals are calculated for sunrise in Kathmandu. Official holidays and printed almanacs may differ.'], nofest:['यो महिना मुख्य चाडपर्व छैन।','Yo mahina mukhya chadparba chhaina.','इस महीने मुख्य त्योहार नहीं है।','No major festival this month.'], prev:['अघिल्लो महिना','Aghillo mahina','पिछला महीना','Previous month'], next:['अर्को महिना','Arko mahina','अगला महीना','Next month'], gotoday:['आज','Aaja','आज','Today'], conv:['मिति बदल्नुहोस्','Miti badalnus','तारीख बदलें','Convert a date'],
rates:['मुद्रा विनिमय दर','Mudra binimaya dar','मुद्रा विनिमय दर','Exchange rates'], cur:['मुद्रा','Mudra','मुद्रा','Currency'], buy:['खरिद','Kharid','ख़रीद','Buying'], sell:['बिक्री','Bikri','बिक्री','Selling'], nrb:['नेपाल राष्ट्र बैंक','Nepal Rastra Bank','नेपाल राष्ट्र बैंक','Nepal Rastra Bank'], amount:['रकम','Rakam','राशि','Amount'], inrs:['नेपाली रुपैयाँ (खरिद दरमा)','Nepali rupaiya (kharid dar ma)','नेपाली रुपये (ख़रीद दर पर)','In Nepali rupees, at the buying rate'], metal:['सुन र चाँदी','Sun ra chandi','सोना और चाँदी','Gold and silver'], gold:['छापावाल सुन','Chhapawal sun','शुद्ध सोना','Fine gold'], silver:['चाँदी','Chandi','चाँदी','Silver'], tola:['प्रति तोला','prati tola','प्रति तोला','per tola'], same:['स्थिर','sthir','स्थिर','unchanged'], fene:['नेपाल सुनचाँदी व्यवसायी महासंघको भाउ','Nepal Sunchandi Byabasayi Mahasangh ko bhau','नेपाल सोना-चाँदी व्यवसायी महासंघ का भाव','Price set by the Federation of Nepal Gold and Silver Dealers’ Associations'], heads:['मुख्य समाचार','Mukhya samachar','मुख्य समाचार','Top headlines'], more:['सबै हेर्नुहोस्','Sabai hernus','सब देखें','See all'], find:['समाचार खोज्नुहोस्','Samachar khojnus','समाचार खोजें','Search the news'], findph:['जस्तै: दशैं, नेप्से, मौसम','Jastai: Dashain, NEPSE, mausam','जैसे: नेप्से, मौसम','Such as NEPSE, weather, cricket'], gfind:['गुगल न्युजमा खोज्नुहोस्','Google News ma khojnus','गूगल न्यूज़ में खोजें','Search Google News'], sites:['समाचारका साइट','Samachar ka site','समाचार साइटें','News sites'], fresh:['ताजा गर्नुहोस्','Taja garnus','ताज़ा करें','Refresh'], asof:['{x} को','{x} ko','{x} का','As of {x}'], stale:['पुरानो हुन सक्छ। ताजा गर्नुहोस्।','Purano huna sakchha. Taja garnus.','पुराना हो सकता है। ताज़ा करें।','This may be out of date. Refresh it.'], noload:['अहिले ल्याउन सकिएन।','Ahile lyauna sakiena.','अभी नहीं ला सके।','Could not load this right now.'], webnote:['AI ले वेबबाट खोजेको। किनबेच अघि स्रोतमा जाँच्नुहोस्।','AI le web bata khojeko. Kinbech aghi srot ma jachnus.','AI ने वेब से खोजा। लेन-देन से पहले स्रोत पर जाँचें।','Found on the web by AI. Check the source before you buy or sell.'], src:['स्रोत','Srot','स्रोत','Source'],
camera:['क्यामेरा','Camera','कैमरा','Camera'], gallery:['फोटो छान्नुहोस्','Photo chhannus','फोटो चुनें','Choose a photo'], gin:['Google बाट लगइन','Google bata login','Google से लॉगिन','Sign in with Google'], ain:['Apple बाट लगइन','Apple bata login','Apple से लॉगिन','Sign in with Apple'], out:['लगआउट','Logout','लॉगआउट','Sign out'], kill:['खाता मेट्नुहोस्','Khata metnus','खाता मिटाएँ','Delete my account'], guest:['लगइन नगरी पनि पात्रो, कुण्डली, दर र समाचार चल्छ। AI फलका लागि लगइन गर्नुहोस्।','Login nagari pani patro, kundali, dar ra samachar chalchha. AI fal ko lagi login garnus.','बिना लॉगिन भी कैलेंडर, कुंडली, दर और समाचार चलते हैं। AI फल के लिए लॉगिन करें।','The calendar, kundali, rates and news work without signing in. Sign in for AI readings.'], soon:['AI फल चाँडै खुल्छ।','AI fal chadai khulchha.','AI फल जल्द खुलेगा।','AI readings open soon.'], loginbad:['लगइन भएन। फेरि गर्नुहोस्।','Login bhayena. Pheri garnus.','लॉगिन नहीं हुआ। फिर करें।','Sign-in did not work. Try again.'], consent:['फल बनाउन तपाईंको जन्म विवरण, प्रश्न र हातको फोटो Claude AI (Anthropic) लाई पठाइन्छ। ठीक छ?','Fal banauna tapai ko janma vivaran, prasna ra haat ko photo Claude AI (Anthropic) lai pathaincha. Thik chha?','फल बनाने के लिए आपका जन्म विवरण, सवाल और हाथ की फोटो Claude AI (Anthropic) को भेजी जाती है। ठीक है?','To make a reading, your birth details, questions and palm photo are sent to Claude AI (Anthropic). Is that all right?'], agree:['ठीक छ','Thik chha','ठीक है','Agree'],
future:['भविष्य','Bhavishya','भविष्य','Future'],
seefuture:['मेरो भविष्य हेर्नुहोस्','Mero bhavishya hernus','मेरा भविष्य देखें','See my future'],
f_head:['जीवनका ८ पक्ष','Jeevan ka 8 paksha','जीवन के 8 पक्ष','Eight sides of your life'],
f_note:['कुण्डलीको भाव, भावको स्वामी र दृष्टि हेरेर निकालिएको। हातको फोटो भए हात पनि मिलाइन्छ।','Kundali ko bhav, bhav ko swami ra drishti herera nikaleko. Haat ko photo bhaye haat pani milaincha.','कुंडली के भाव, भाव के स्वामी और दृष्टि देखकर निकाला गया। हाथ की फोटो हो तो हाथ भी मिलाया जाता है।','Worked out from the houses, their lords and aspects in your chart. If you add a palm photo, the palm is compared too.'],
v_strong:['बलियो','Baliyo','मज़बूत','Strong'],
v_mixed:['मिश्रित','Mishrit','मिला-जुला','Mixed'],
v_effort:['मेहनत चाहिने','Mehnat chahine','मेहनत चाहिए','Needs effort'],
whyq:['किन यस्तो?','Kina yesto?','ऐसा क्यों?','Why this?'],
y_lord:['भाव {h} को स्वामी {g}, {r} राशिमा, भाव {b} मा {s}','Bhav {h} ko swami {g}, {r} rashi ma, bhav {b} ma {s}','भाव {h} का स्वामी {g}, {r} राशि में, भाव {b} में {s}','Lord of house {h}, {g}, is in {r}, house {b} {s}'],
y_occ:['भाव {h} मा {g}','Bhav {h} ma {g}','भाव {h} में {g}','In house {h}: {g}'],
y_jup:['भाव {h} मा बृहस्पतिको शुभ दृष्टि','Bhav {h} ma Brihaspati ko shubha drishti','भाव {h} पर बृहस्पति की शुभ दृष्टि','Jupiter’s helpful aspect on house {h}'],
y_sat:['भाव {h} मा शनिको दृष्टि: ढिलो, तर टिकाउ','Bhav {h} ma Shani ko drishti: dhilo, tara tikau','भाव {h} पर शनि की दृष्टि: देर से, पर टिकाऊ','Saturn’s aspect on house {h}: slower, but lasting'],
y_kar:['कारक ग्रह {g}: {s}','Karak graha {g}: {s}','कारक ग्रह {g}: {s}','Significator {g}: {s}'],
p_line:['हातमा {l} देखियो। {x}','Haat ma {l} dekhiyo. {x}','हाथ में {l} दिखी। {x}','On the palm, the {l} is visible. {x}'],
p_noline:['फोटोमा {l} देखिएन। यसको अर्थ नराम्रो होइन।','Photo ma {l} dekhiena. Yesko artha naramro hoina.','फोटो में {l} नहीं दिखी। इसका मतलब बुरा नहीं है।','The {l} was not visible in the photo. That does not mean anything bad.'],
p_mount:['हातमा {l} पर्वत: {x}','Haat ma {l} parbat: {x}','हाथ में {l} पर्वत: {x}','On the palm, the {l} mount: {x}'],
agree2:['हात र कुण्डली दुवैले साथ दिन्छ','Haat ra kundali duwai le sath dinchha','हाथ और कुंडली दोनों साथ देते हैं','Palm and chart agree'],
differ2:['हात र कुण्डलीले फरक संकेत दिन्छ','Haat ra kundali le farak sanket dinchha','हाथ और कुंडली अलग संकेत देते हैं','Palm and chart point different ways'],
addpalm:['हातको फोटो थपेर दुवै मिलाउनुहोस्','Haat ko photo thapera duwai milaunus','हाथ की फोटो जोड़कर दोनों मिलाएँ','Add a palm photo to compare both'],
addchart:['भविष्यको समय हेर्न जन्म विवरण राख्नुहोस्','Bhavishya ko samaya herna janma vivaran rakhnus','आगे का समय देखने के लिए जन्म विवरण भरें','Add birth details to see the time ahead'],
a_study:['पढाइ र बुद्धि','Padhai ra buddhi','पढ़ाई और बुद्धि','Study and mind'],
a_work:['काम र नाम','Kaam ra naam','काम और नाम','Work and name'],
a_love:['विवाह र सम्बन्ध','Bibaha ra sambandha','विवाह और रिश्ते','Marriage and relationships'],
a_home:['घर, जग्गा र आमाको सुख','Ghar, jagga ra aama ko sukha','घर, ज़मीन और माँ का सुख','Home, land and mother’s care'],
a_fortune:['भाग्य र धर्म','Bhagya ra dharma','भाग्य और धर्म','Fortune and dharma'],
a_abroad:['विदेश र यात्रा','Bidesh ra yatra','विदेश और यात्रा','Travel and living abroad'],
nature_strong:['आत्मविश्वास बलियो देखिन्छ। आफैं अघि बढ्ने र अरूलाई बाटो देखाउने झुकाव हुन्छ।','Aatmabishwas baliyo dekhinchha. Afai aghi badhne ra aru lai bato dekhaune jhukab hunchha.','आत्मविश्वास मज़बूत दिखता है। खुद आगे बढ़ने और दूसरों को राह दिखाने का झुकाव होता है।','Confidence looks strong, with a tendency to start things and guide others.'],
nature_mixed:['कहिले निडर, कहिले सोचमा अल्झिने स्वभाव। भरोसा गर्ने मानिस साथ भए राम्रो निर्णय हुन्छ।','Kahile nidar, kahile soch ma aljhine swabhav. Bharosa garne manchhe sath bhaye ramro nirnaya hunchha.','कभी निडर, कभी सोच में उलझने वाला स्वभाव। भरोसेमंद साथ हो तो फ़ैसले अच्छे होते हैं।','Sometimes bold, sometimes caught in thought. Decisions go better with someone trusted beside you.'],
nature_effort:['आफूमाथि शंका आउन सक्छ। सानो काम दिनदिनै पूरा गर्दा आत्मबल बढ्छ।','Afu mathi shanka auna sakchha. Sano kaam dindinai pura garda aatmabal badhchha.','खुद पर शक आ सकता है। रोज़ छोटा काम पूरा करने से आत्मबल बढ़ता है।','Self-doubt may come up. Finishing one small thing each day builds strength.'],
study_strong:['सिक्ने शक्ति राम्रो छ। पढाइ, परीक्षा र नयाँ सीपमा ध्यान दिए फल राम्रो आउने संकेत।','Sikne shakti ramro chha. Padhai ra naya sip ma dhyan diye fal ramro aaune sanket.','सीखने की शक्ति अच्छी है। पढ़ाई और नए हुनर पर ध्यान दें तो अच्छे फल का संकेत।','A good capacity to learn. Steady study and new skills are favoured.'],
study_mixed:['बुझ्ने क्षमता छ, तर ध्यान बाँडिन्छ। एक पटकमा एउटा विषय समात्नुहोस्।','Bujhne kshamata chha, tara dhyan badinchha. Ek patak ma euta bishaya samatnus.','समझने की क्षमता है, पर ध्यान बँटता है। एक बार में एक विषय पकड़ें।','The ability is there but attention scatters. Take one subject at a time.'],
study_effort:['पढाइमा अवरोध वा ढिलाइ हुन सक्छ। नियमित समय र राम्रो गुरुले ठूलो फरक पार्छ।','Padhai ma avarodh wa dhilai huna sakchha. Niyamit samaya ra ramro guru le thulo farak parchha.','पढ़ाई में रुकावट या देरी हो सकती है। नियमित समय और अच्छा गुरु बड़ा फ़र्क़ डालते हैं।','Study may meet delays. Regular hours and a good teacher make a big difference.'],
work_strong:['काममा नाम कमाउने संकेत बलियो छ। जिम्मेवारी लिए माथि उठ्ने योग।','Kaam ma naam kamaune sanket baliyo chha. Jimmewari liye mathi uthne yog.','काम में नाम कमाने का संकेत मज़बूत है। ज़िम्मेदारी लें तो ऊपर उठने का योग।','Strong signs for making a name through work. Taking responsibility lifts you.'],
work_mixed:['काममा उतारचढाव आउँछ। सीप थप्दै गए बीचतिर स्थिरता आउने देखिन्छ।','Kaam ma utarchadhab aunchha. Sip thapdai gaye bistarai sthirta aaune dekhinchha.','काम में उतार-चढ़ाव आते हैं। हुनर बढ़ाते रहें तो धीरे-धीरे स्थिरता दिखती है।','Work has ups and downs. Stability comes gradually as you keep adding skills.'],
work_effort:['काममा मेहनत अनुसार फल ढिलो आउन सक्छ। काम बारम्बार नबदली एउटैमा जरा गाड्नुहोस्।','Kaam ma mehnat anusar fal dhilo auna sakchha. Kaam barambar nabadali eutai ma jara gadnus.','काम में मेहनत का फल देर से आ सकता है। बार-बार काम न बदलें, एक में जड़ जमाएँ।','Results at work may come late. Put down roots in one line instead of switching often.'],
money_strong:['धन जोड्ने र आम्दानीका धेरै बाटो खुल्ने संकेत। बचतको बानीले यसलाई टिकाउँछ।','Dhan jodne ra aamdani ka dherai bato khulne sanket. Bachat ko bani le yeslai tikauchha.','धन जोड़ने और आमदनी के कई रास्ते खुलने का संकेत। बचत की आदत इसे टिकाती है।','Signs of earning in more than one way and building savings. The habit of saving makes it last.'],
money_mixed:['पैसा आउँछ र जान्छ पनि। आउने बित्तिकै केही भाग छुट्याउनुहोस्।','Paisa aunchha ra janchha pani. Aaune bittikai kehi bhag chhutyaunus.','पैसा आता है और जाता भी है। आते ही कुछ हिस्सा अलग रखें।','Money comes and also goes. Set a part aside as soon as it arrives.'],
money_effort:['खर्च वा उधारोले दबाब दिन सक्छ। लेखा राख्ने र जमानी नबस्ने बानी राम्रो।','Kharcha wa udharo le dabab dina sakchha. Lekha rakhne ra jamani nabasne bani ramro.','ख़र्च या उधार दबाव दे सकते हैं। हिसाब रखना और ज़मानत न लेना अच्छी आदत है।','Spending or lending may press on you. Keep accounts and avoid standing surety.'],
love_strong:['सम्बन्धमा साथ, सम्मान र सहयोग पाउने संकेत। जीवनसाथीबाट प्रगतिमा मद्दत मिल्न सक्छ।','Sambandha ma sath, samman ra sahayog paune sanket. Jeevansathi bata pragati ma maddat milna sakchha.','रिश्ते में साथ, सम्मान और सहयोग का संकेत। जीवनसाथी से तरक्की में मदद मिल सकती है।','Signs of companionship, respect and support. A partner may help your progress.'],
love_mixed:['माया गहिरो हुन्छ, तर कुरा मनमै राख्दा गलतफहमी हुन्छ। खुलेर बोल्नु नै उपाय।','Maya gahiro hunchha, tara kura man mai rakhda galatfahami hunchha. Khulera bolnu nai upaya.','प्रेम गहरा होता है, पर बात मन में रखने से ग़लतफ़हमी होती है। खुलकर बोलना ही उपाय है।','Feelings run deep, but keeping them inside causes misunderstanding. Speaking openly is the remedy.'],
love_effort:['सम्बन्ध बिस्तारै बन्छ र धैर्य माग्छ। हतारमा निर्णय नगरी राम्ररी चिन्नुहोस्।','Sambandha bistarai banchha ra dhairya magchha. Hatar ma nirnaya nagari ramrari chinnus.','रिश्ता धीरे बनता है और धैर्य माँगता है। जल्दी में फ़ैसला न करें, अच्छी तरह पहचानें।','Relationships build slowly and ask for patience. Get to know someone well before deciding.'],
home_strong:['घरको सुख र आमाको साथ राम्रो देखिन्छ। घरजग्गा वा सवारी जोड्ने संकेत।','Ghar ko sukha ra aama ko sath ramro dekhinchha. Ghar jagga wa sawari jodne sanket.','घर का सुख और माँ का साथ अच्छा दिखता है। घर-ज़मीन या वाहन जोड़ने का संकेत।','Home comfort and a mother’s support look good, with signs of gaining a home, land or vehicle.'],
home_mixed:['घरमा सुख छ, तर जिम्मेवारी पनि छ। घर र कामको समय मिलाउनु पर्छ।','Ghar ma sukha chha, tara jimmewari pani chha. Ghar ra kaam ko samaya milaunu parchha.','घर में सुख है, पर ज़िम्मेदारी भी है। घर और काम का समय मिलाना पड़ता है।','Home brings comfort and also duty. Balance time between home and work.'],
home_effort:['घर सर्ने वा मन अशान्त हुने बेला आउन सक्छ। परिवारसँग नियमित समय राख्नुहोस्।','Ghar sarne wa man ashanta hune bela auna sakchha. Pariwar sanga niyamit samaya rakhnus.','घर बदलने या मन अशांत होने का समय आ सकता है। परिवार के साथ नियमित समय रखें।','There may be moves or restless spells. Keep regular time with family.'],
fortune_strong:['भाग्यको साथ र गुरु, बुवा वा अग्रजको आशीर्वाद बलियो छ। सही समयमा मद्दत पुग्ने संकेत।','Bhagya ko sath ra guru, buwa wa agraja ko aashirbad baliyo chha. Sahi samaya ma maddat pugne sanket.','भाग्य का साथ और गुरु, पिता या बड़ों का आशीर्वाद मज़बूत है। सही समय पर मदद मिलने का संकेत।','Fortune and the blessing of teachers, father or elders look strong. Help tends to arrive in time.'],
fortune_mixed:['भाग्यले आधा साथ दिन्छ, आधा आफ्नै कर्मले। सेवा र सत्संगले बाटो खोल्छ।','Bhagya le aadha sath dinchha, aadha afnai karma le. Sewa ra satsang le bato kholchha.','भाग्य आधा साथ देता है, आधा अपना कर्म। सेवा और सत्संग रास्ता खोलते हैं।','Fortune gives half, your own karma the other half. Service and good company open the way.'],
fortune_effort:['भाग्यभन्दा कर्मले बढी दिने कुण्डली। मिहिनेतबाट बनेको कुरा तपाईंसँग टिक्छ।','Bhagya bhanda karma le badhi dine kundali. Mihinet bata baneko kura tapai sanga tikchha.','भाग्य से ज़्यादा कर्म से देने वाली कुंडली। मेहनत से बनी चीज़ आपके पास टिकती है।','A chart that gives more through effort than luck. What you build by work stays with you.'],
abroad_strong:['टाढाको ठाउँ, विदेश वा यात्राबाट लाभ हुने संकेत बलियो।','Tadha ko thau, bidesh wa yatra bata labh hune sanket baliyo.','दूर जगह, विदेश या यात्रा से लाभ का संकेत मज़बूत।','Strong signs of benefit from distant places, travel or life abroad.'],
abroad_mixed:['यात्रा हुन्छ, तर सबै फलदायी हुँदैन। कागज र खर्च पहिले नै मिलाउनुहोस्।','Yatra hunchha, tara sabai faldayi hudaina. Kagaj ra kharcha pahile nai milaunus.','यात्रा होती है, पर हर एक फलदायी नहीं। काग़ज़ और ख़र्च पहले ही ठीक कर लें।','Travel happens, though not all of it pays. Settle papers and costs beforehand.'],
abroad_effort:['विदेशमा खर्च वा ढिलाइ बढी हुन सक्छ। आफ्नै ठाउँमा जरा बलियो पार्दा राम्रो।','Bidesh ma kharcha wa dhilai badhi huna sakchha. Afnai thau ma jara baliyo parda ramro.','विदेश में ख़र्च या देरी ज़्यादा हो सकती है। अपनी जगह पर जड़ मज़बूत करना अच्छा।','Going abroad may bring more cost or delay. Strengthening roots at home serves well.'],
f_lagna:['स्वभाव','Swabhav','स्वभाव','Temperament'],
l0:['छिटो, साहसी र सिधा बोल्ने','chhito, sahasi ra sidha bolne','तेज़, साहसी और सीधा बोलने वाला','quick, brave and direct'],
l1:['स्थिर, धैर्यवान् र सुन्दर कुरा मन पराउने','sthir, dhairyawan ra sundar kura man paraune','स्थिर, धैर्यवान और सुंदर चीज़ों का प्रेमी','steady, patient and fond of beauty'],
l2:['जिज्ञासु, बोल्न सिपालु र चञ्चल','jigyasu, bolna sipalu ra chanchal','जिज्ञासु, बोलने में निपुण और चंचल','curious, good with words and restless'],
l3:['माया गर्ने, भावुक र परिवारप्रेमी','maya garne, bhavuk ra pariwarpremi','स्नेही, भावुक और परिवारप्रेमी','caring, emotional and close to family'],
l4:['स्वाभिमानी, उदार र नेतृत्व गर्ने','swabhimani, udar ra netritwa garne','स्वाभिमानी, उदार और नेतृत्व करने वाला','proud, generous and a natural leader'],
l5:['मिहिन, व्यावहारिक र सेवाभावी','mihin, byabaharik ra sewabhavi','बारीक़ी देखने वाला, व्यावहारिक और सेवाभावी','careful, practical and helpful'],
l6:['मिलनसार, न्यायप्रेमी र कलाप्रेमी','milansar, nyayapremi ra kalapremi','मिलनसार, न्यायप्रिय और कलाप्रेमी','sociable, fair-minded and artistic'],
l7:['गहिरो सोच्ने, दृढ र गोप्य','gahiro sochne, dridha ra gopya','गहरा सोचने वाला, दृढ़ और गोपनीय','deep, determined and private'],
l8:['आशावादी, धर्मप्रेमी र स्वतन्त्र','aashabadi, dharmapremi ra swatantra','आशावादी, धर्मप्रेमी और स्वतंत्र','hopeful, principled and free-spirited'],
l9:['अनुशासित, मिहिनेती र महत्वाकांक्षी','anushasit, mihineti ra mahatwakankshi','अनुशासित, मेहनती और महत्वाकांक्षी','disciplined, hard-working and ambitious'],
l10:['स्वतन्त्र विचार, समाजसेवी र नयाँ सोच्ने','swatantra bichar, samajsewi ra naya sochne','स्वतंत्र विचार, समाजसेवी और नया सोचने वाला','independent, community-minded and inventive'],
l11:['कोमल, दयालु र कल्पनाशील','komal, dayalu ra kalpanashil','कोमल, दयालु और कल्पनाशील','gentle, kind and imaginative'],
f_job:['मिल्ने काम','Milne kaam','अनुकूल काम','Work that suits'],
j_Sun:['सरकारी सेवा, नेतृत्व, व्यवस्थापन','sarkari sewa, netritwa, byabasthapan','सरकारी सेवा, नेतृत्व, प्रबंधन','public service, leadership, management'],
j_Moon:['खाना, पानी, यात्रा, हेरचाह र जनसम्पर्क','khana, pani, yatra, herchah ra janasamparka','खाना, पानी, यात्रा, देखभाल और जनसंपर्क','food, water, travel, care and public contact'],
j_Mars:['सेना, प्रहरी, इन्जिनियरिङ, जग्गा र मेसिन','sena, prahari, engineering, jagga ra machine','सेना, पुलिस, इंजीनियरिंग, ज़मीन और मशीन','army, police, engineering, land and machines'],
j_Mercury:['व्यापार, लेखा, लेखन, कम्प्युटर र सञ्चार','byapar, lekha, lekhan, computer ra sanchar','व्यापार, लेखा, लेखन, कंप्यूटर और संचार','trade, accounts, writing, computers and media'],
j_Jupiter:['शिक्षण, कानुन, सल्लाह, बैंक र धर्म','shikshan, kanun, sallah, bank ra dharma','शिक्षण, कानून, सलाह, बैंक और धर्म','teaching, law, advice, banking and religion'],
j_Venus:['कला, संगीत, भिडियो, फेसन र सौन्दर्य','kala, sangeet, video, fashion ra saundarya','कला, संगीत, वीडियो, फ़ैशन और सौंदर्य','art, music, video, fashion and beauty'],
j_Saturn:['उद्योग, निर्माण, कृषि र लामो सेवा','udyog, nirman, krishi ra lamo sewa','उद्योग, निर्माण, खेती और लंबी सेवा','industry, construction, farming and long service'],
f_time:['अब आउने समय','Aba aaune samaya','आने वाला समय','The time ahead'],
f_timen:['विंशोत्तरी महादशा र अन्तर्दशा अनुसार।','Vimshottari mahadasha ra antardasha anusar.','विंशोत्तरी महादशा और अंतर्दशा के अनुसार।','By Vimshottari mahadasha and antardasha.'],
t_strong:['अघि बढ्न राम्रो समय। नयाँ काम सुरु गर्न सकिन्छ।','Aghi badhna ramro samaya. Naya kaam suru garna sakinchha.','आगे बढ़ने का अच्छा समय। नया काम शुरू किया जा सकता है।','A good time to move forward and begin new things.'],
t_mixed:['केही पाइन्छ, केही कुर्नुपर्छ। योजना बनाएर चल्ने समय।','Kehi painchha, kehi kurnu parchha. Yojana banayera chalne samaya.','कुछ मिलेगा, कुछ का इंतज़ार। योजना बनाकर चलने का समय।','Some things come, some must wait. A time to go by plan.'],
t_effort:['बिस्तारै चल्ने र भएको कुरा सम्हाल्ने समय। ठूलो निर्णय सोचेर गर्नुहोस्।','Bistarai chalne ra bhayeko kura samhalne samaya. Thulo nirnaya sochera garnus.','धीरे चलने और जो है उसे सँभालने का समय। बड़े फ़ैसले सोचकर करें।','A time to go slowly and look after what you have. Think big decisions through.'],
theme:['मुख्य विषय','Mukhya bishaya','मुख्य विषय','Main themes'],
f_go:['अहिलेको गोचर','Ahile ko gochar','अभी का गोचर','Transits now'],
go_line:['{g} {r} राशिमा, तपाईंको चन्द्रबाट {h} औं','{g} {r} rashi ma, tapai ko Chandra bata {h} au','{g} {r} राशि में, आपके चंद्र से {h}वाँ','{g} in {r}, place {h} from your Moon'],
go_good:['शुभ स्थान','Shubha sthan','शुभ स्थान','favourable place'],
go_slow:['धैर्यको समय','Dhairya ko samaya','धैर्य का समय','a time for patience'],
f_ai:['विस्तृत भविष्यवाणी','Bistrit bhavishyabani','विस्तृत भविष्यवाणी','Detailed prediction'],
f_ain:['माथिको नतिजा, हात र कुण्डली जोडेर AI ले विस्तारमा भन्छ।','Mathi ko natija, haat ra kundali jodera AI le bistar ma bhanchha.','ऊपर का नतीजा, हाथ और कुंडली जोड़कर AI विस्तार से बताता है।','AI explains the results above in detail, joining palm and chart.'],
g5:['भविष्य: भावको स्वामी र दशाको नियम बृहत् पराशर होराशास्त्रको, गोचर र पेशाको नियम फलदीपिकाको परम्परा। बलियो वा मिश्रित भन्ने अंक यो एपको आफ्नै हिसाब हो।','Bhavishya: bhav ko swami ra dasha ko niyam Brihat Parashara Hora Shastra ko, gochar ra pesha ko niyam Phaladeepika ko parampara. Baliyo wa mishrit bhanne hisab yo app ko afnai ho.','भविष्य: भाव के स्वामी और दशा के नियम बृहत् पराशर होराशास्त्र के, गोचर और पेशे के नियम फलदीपिका की परंपरा के। मज़बूत या मिला-जुला का हिसाब इस ऐप का अपना है।','Future: house lords and dasha follow Brihat Parashara Hora Shastra; transits and livelihood follow Phaladeepika. Adding them up to strong or mixed is this app’s own method.'],
h1:['आफ्नो आत्मबल','afno aatmabal','अपना आत्मबल','self and confidence'],
h2:['बचत र परिवार','bachat ra pariwar','बचत और परिवार','savings and family'],
h3:['साहस र दाजुभाइ दिदीबहिनी','sahas ra dajubhai didibahini','साहस और भाई-बहन','courage and siblings'],
h4:['घर र आमा','ghar ra aama','घर और माँ','home and mother'],
h5:['पढाइ र सिर्जना','padhai ra sirjana','पढ़ाई और सृजन','study and creativity'],
h6:['मिहिनेत र प्रतिस्पर्धा','mihinet ra pratispardha','मेहनत और मुक़ाबला','hard work and competition'],
h7:['साझेदारी र सम्बन्ध','sajhedari ra sambandha','साझेदारी और रिश्ते','partnership and relationships'],
h8:['परिवर्तन र खोज','pariwartan ra khoj','बदलाव और खोज','change and research'],
h9:['भाग्य र धर्म','bhagya ra dharma','भाग्य और धर्म','fortune and dharma'],
h10:['काम र नाम','kaam ra naam','काम और नाम','work and name'],
h11:['लाभ र साथीभाइ','labh ra sathibhai','लाभ और मित्र','gains and friends'],
h12:['खर्च र टाढाको यात्रा','kharcha ra tadha ko yatra','ख़र्च और दूर की यात्रा','spending and distant travel'],
fb:['यो एप कस्तो लाग्यो?','Yo app kasto lagyo?','यह ऐप कैसा लगा?','How do you like the app?'], fbph:['सुझाव लेख्नुहोस्','Sujhab lekhnus','सुझाव लिखें','Write a suggestion'], fbsend:['पठाउनुहोस्','Pathaunus','भेजें','Send'], thanks:['धन्यवाद!','Dhanyabad!','धन्यवाद!','Thank you!'], fbfail:['पठाउन सकिएन।','Pathauna sakiena.','भेजा नहीं जा सका।','It could not be sent.'],
e_ai:['Claude खाताबाट लगइन गरेर खोल्दा मात्र AI फल चल्छ। अनुमति माग्दा Allow थिच्नुहोस्।','Claude account bata login garera kholda matra AI fal chalchha. Anumati magda Allow thichnus.','AI फल तभी चलता है जब Claude खाते से लॉगिन हो। अनुमति माँगने पर Allow दबाएँ।','AI readings need you to be signed in to Claude and to press Allow when asked.'], e_rate:['अहिले धेरै प्रयोग भयो। केही बेरपछि फेरि गर्नुहोस्।','Ahile dherai prayog bhayo. Kehi ber pachhi pheri garnus.','अभी बहुत इस्तेमाल हो गया। थोड़ी देर बाद फिर करें।','Too many requests for now. Try again later.'], e_img:['यो फोटो चलेन। JPG वा PNG फोटो राख्नुहोस्।','Yo photo chalena. JPG wa PNG photo rakhnus.','यह फोटो नहीं चली। JPG या PNG फोटो दें।','That photo could not be used. Try a JPG or PNG.'], e_any:['जडान बिग्रियो। फेरि थिच्नुहोस्।','Jadan bigriyo. Pheri thichnus.','कनेक्शन टूट गया। फिर दबाएँ।','The connection failed. Press again.'], e_day:['आजको सीमा पुग्यो। भोलि फेरि आउनुहोस्।','Aaja ko sima pugyo. Bholi pheri aaunus.','आज की सीमा पूरी हुई। कल फिर आएँ।','You have reached today’s limit. Come back tomorrow.'], off:['यो सुविधा अहिले बन्द छ।','Yo subidha ahile banda chha.','यह सुविधा अभी बंद है।','This feature is switched off right now.']
};
const LATIN = {
 rashi: 'Mesh,Vrishabha,Mithun,Karka,Simha,Kanya,Tula,Vrishchika,Dhanu,Makar,Kumbha,Meen', rashiEn: 'Aries,Taurus,Gemini,Cancer,Leo,Virgo,Libra,Scorpio,Sagittarius,Capricorn,Aquarius,Pisces',
 graha: 'Surya,Chandra,Mangal,Budha,Brihaspati,Shukra,Shani,Rahu,Ketu', grahaEn: 'Sun,Moon,Mars,Mercury,Jupiter,Venus,Saturn,Rahu,Ketu',
 nak: 'Ashwini,Bharani,Krittika,Rohini,Mrigashira,Ardra,Punarvasu,Pushya,Ashlesha,Magha,Purva Phalguni,Uttara Phalguni,Hasta,Chitra,Swati,Vishakha,Anuradha,Jyeshtha,Mula,Purva Ashadha,Uttara Ashadha,Shravana,Dhanishta,Shatabhisha,Purva Bhadrapada,Uttara Bhadrapada,Revati',
 tithi: 'Pratipada,Dwitiya,Tritiya,Chaturthi,Panchami,Shashthi,Saptami,Ashtami,Navami,Dashami,Ekadashi,Dwadashi,Trayodashi,Chaturdashi,Purnima,Aunsi', paksha: 'Shukla,Krishna',
 yoga: 'Vishkambha,Priti,Ayushman,Saubhagya,Shobhana,Atiganda,Sukarma,Dhriti,Shula,Ganda,Vriddhi,Dhruva,Vyaghata,Harshana,Vajra,Siddhi,Vyatipata,Variyana,Parigha,Shiva,Siddha,Sadhya,Shubha,Shukla,Brahma,Indra,Vaidhriti',
 karana: 'Bava,Balava,Kaulava,Taitila,Gara,Vanija,Vishti,Shakuni,Chatushpada,Naga,Kimstughna',
 day: 'Aaitabar,Sombar,Mangalbar,Budhabar,Bihibar,Shukrabar,Shanibar', dayEn: 'Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday',
 bs: 'Baisakh,Jestha,Asar,Shrawan,Bhadra,Asoj,Kartik,Mangsir,Poush,Magh,Falgun,Chaitra', ad: 'January,February,March,April,May,June,July,August,September,October,November,December', abbr: 'Su,Mo,Ma,Me,Ju,Ve,Sa,Ra,Ke',
 yg: 'Gajakesari,Budhaditya,Chandra-Mangal,Ruchaka,Bhadra,Hamsa,Malavya,Shasha'
};
const DEVA = {
 rashi: 'मेष,वृष,मिथुन,कर्कट,सिंह,कन्या,तुला,वृश्चिक,धनु,मकर,कुम्भ,मीन', graha: 'सूर्य,चन्द्र,मङ्गल,बुध,बृहस्पति,शुक्र,शनि,राहु,केतु',
 nak: 'अश्विनी,भरणी,कृत्तिका,रोहिणी,मृगशिरा,आर्द्रा,पुनर्वसु,पुष्य,आश्लेषा,मघा,पूर्वाफाल्गुनी,उत्तराफाल्गुनी,हस्त,चित्रा,स्वाती,विशाखा,अनुराधा,ज्येष्ठा,मूल,पूर्वाषाढा,उत्तराषाढा,श्रवण,धनिष्ठा,शतभिषा,पूर्वभाद्रपदा,उत्तरभाद्रपदा,रेवती',
 tithi: 'प्रतिपदा,द्वितीया,तृतीया,चतुर्थी,पञ्चमी,षष्ठी,सप्तमी,अष्टमी,नवमी,दशमी,एकादशी,द्वादशी,त्रयोदशी,चतुर्दशी,पूर्णिमा,औंसी', paksha: 'शुक्ल,कृष्ण',
 yoga: 'विष्कम्भ,प्रीति,आयुष्मान्,सौभाग्य,शोभन,अतिगण्ड,सुकर्मा,धृति,शूल,गण्ड,वृद्धि,ध्रुव,व्याघात,हर्षण,वज्र,सिद्धि,व्यतिपात,वरीयान्,परिघ,शिव,सिद्ध,साध्य,शुभ,शुक्ल,ब्रह्म,इन्द्र,वैधृति',
 karana: 'बव,बालव,कौलव,तैतिल,गर,वणिज,विष्टि,शकुनि,चतुष्पद,नाग,किंस्तुघ्न', day: 'आइतबार,सोमबार,मङ्गलबार,बुधबार,बिहीबार,शुक्रबार,शनिबार',
 bs: 'बैशाख,जेठ,असार,साउन,भदौ,असोज,कात्तिक,मंसिर,पुस,माघ,फागुन,चैत', ad: 'जनवरी,फेब्रुअरी,मार्च,अप्रिल,मे,जुन,जुलाई,अगस्ट,सेप्टेम्बर,अक्टोबर,नोभेम्बर,डिसेम्बर', abbr: 'सू,चं,मं,बु,गु,शु,श,रा,के',
 yg: 'गजकेसरी,बुधादित्य,चन्द्र-मङ्गल,रुचक,भद्र,हंस,मालव्य,शश'
};
const HINDI = { day: 'रविवार,सोमवार,मंगलवार,बुधवार,गुरुवार,शुक्रवार,शनिवार', rashi: 'मेष,वृषभ,मिथुन,कर्क,सिंह,कन्या,तुला,वृश्चिक,धनु,मकर,कुंभ,मीन', graha: 'सूर्य,चंद्र,मंगल,बुध,बृहस्पति,शुक्र,शनि,राहु,केतु', ad: 'जनवरी,फ़रवरी,मार्च,अप्रैल,मई,जून,जुलाई,अगस्त,सितंबर,अक्टूबर,नवंबर,दिसंबर' };
const AKSHAR = 'चु चे चो ला ली लू ले लो अ ई उ ए ओ वा वी वू वे वो का की कु घ ङ छ के को हा ही हु हे हो डा डी डू डे डो मा मी मू मे मो टा टी टू टे टो पा पी पू ष ण ठ पे पो रा री रू रे रो ता ती तू ते तो ना नी नू ने नो या यी यू ये यो भा भी भू धा फा ढा भे भो जा जी खी खू खे खो गा गी गू गे गो सा सी सू से सो दा दी दू थ झ ञ दे दो चा ची'.split(' ');
const AKSHAR_L = 'Chu Che Cho La Li Lu Le Lo A I U E O Wa Wi Wu We Wo Ka Ki Ku Gha Nga Chha Ke Ko Ha Hi Hu He Ho Da Di Du De Do Ma Mi Mu Me Mo Ta Ti Tu Te To Pa Pi Pu Sha Na Tha Pe Po Ra Ri Ru Re Ro Ta Ti Tu Te To Na Ni Nu Ne No Ya Yi Yu Ye Yo Bha Bhi Bhu Dha Pha Dha Bhe Bho Ja Ji Khi Khu Khe Kho Ga Gi Gu Ge Go Sa Si Su Se So Da Di Du Tha Jha Nya De Do Cha Chi'.split(' ');
// code | own name | English name. The first four are hand-written above.
const LANGS = `ne|नेपाली|Nepali
rn|Nepali (Roman)|Nepali written in Latin letters, the way Nepalis text each other
hi|हिन्दी|Hindi
en|English|English
mai|मैथिली|Maithili
bho|भोजपुरी|Bhojpuri
new|नेपाल भाषा|Newar (Nepal Bhasa)
taj|तामाङ|Tamang
thr|थारू|Tharu
sa|संस्कृतम्|Sanskrit
bn|বাংলা|Bengali
ur|اردو|Urdu
pa|ਪੰਜਾਬੀ|Punjabi
gu|ગુજરાતી|Gujarati
mr|मराठी|Marathi
ta|தமிழ்|Tamil
te|తెలుగు|Telugu
kn|ಕನ್ನಡ|Kannada
ml|മലയാളം|Malayalam
or|ଓଡ଼ିଆ|Odia
as|অসমীয়া|Assamese
si|සිංහල|Sinhala
dz|རྫོང་ཁ|Dzongkha
bo|བོད་སྐད་|Tibetan
my|မြန်မာ|Burmese
th|ไทย|Thai
lo|ລາວ|Lao
km|ខ្មែរ|Khmer
vi|Tiếng Việt|Vietnamese
id|Bahasa Indonesia|Indonesian
ms|Bahasa Melayu|Malay
fil|Filipino|Filipino
zh|简体中文|Simplified Chinese
zt|繁體中文|Traditional Chinese
ja|日本語|Japanese
ko|한국어|Korean
mn|Монгол|Mongolian
ar|العربية|Arabic
fa|فارسی|Persian
ps|پښتو|Pashto
he|עברית|Hebrew
tr|Türkçe|Turkish
az|Azərbaycanca|Azerbaijani
kk|Қазақша|Kazakh
uz|Oʻzbekcha|Uzbek
ru|Русский|Russian
uk|Українська|Ukrainian
pl|Polski|Polish
cs|Čeština|Czech
sk|Slovenčina|Slovak
hu|Magyar|Hungarian
ro|Română|Romanian
bg|Български|Bulgarian
sr|Српски|Serbian
hr|Hrvatski|Croatian
el|Ελληνικά|Greek
de|Deutsch|German
nl|Nederlands|Dutch
sv|Svenska|Swedish
no|Norsk|Norwegian
da|Dansk|Danish
fi|Suomi|Finnish
fr|Français|French
es|Español|Spanish
pt|Português|Portuguese
it|Italiano|Italian
ka|ქართული|Georgian
hy|Հայերեն|Armenian
sw|Kiswahili|Swahili
am|አማርኛ|Amharic
ha|Hausa|Hausa
yo|Yorùbá|Yoruba
zu|isiZulu|Zulu
af|Afrikaans|Afrikaans`.split('\n').map(r => r.split('|'));

// Festival names: [Devanagari, Latin]
const FESTS = { ramnavami: ['राम नवमी', 'Ram Navami'], buddha: ['बुद्ध जयन्ती', 'Buddha Jayanti'], guru: ['गुरु पूर्णिमा', 'Guru Purnima'], nagpanchami: ['नाग पञ्चमी', 'Nag Panchami'], janai: ['जनै पूर्णिमा / रक्षाबन्धन', 'Janai Purnima / Raksha Bandhan'], krishna: ['श्रीकृष्ण जन्माष्टमी', 'Krishna Janmashtami'], father: ['कुशे औंसी (बुवाको मुख हेर्ने दिन)', 'Kushe Aunsi (Father’s Day)'], teej: ['हरितालिका तीज', 'Haritalika Teej'], rishi: ['ऋषि पञ्चमी', 'Rishi Panchami'], indra: ['इन्द्रजात्रा', 'Indra Jatra'], ghata: ['घटस्थापना', 'Ghatasthapana'], phulpati: ['फूलपाती', 'Phulpati'], ashtami: ['महाअष्टमी', 'Maha Ashtami'], navami: ['महानवमी', 'Maha Navami'], dashami: ['विजया दशमी', 'Vijaya Dashami'], kojagrat: ['कोजाग्रत पूर्णिमा', 'Kojagrat Purnima'], laxmi: ['लक्ष्मी पूजा / कुकुर तिहार', 'Laxmi Puja / Kukur Tihar'], gobar: ['गोवर्धन पूजा / म्हपूजा', 'Govardhan Puja / Mha Puja'], bhaitika: ['भाइटीका', 'Bhai Tika'], chhath: ['छठ पर्व', 'Chhath'], yomari: ['यःमरी पुन्हि / उधौली', 'Yomari Punhi / Udhauli'], saraswati: ['सरस्वती पूजा (वसन्त पञ्चमी)', 'Saraswati Puja (Basanta Panchami)'], shivaratri: ['महाशिवरात्रि', 'Maha Shivaratri'], holi: ['फागु पूर्णिमा (होली)', 'Fagu Purnima (Holi)'], ghode: ['घोडेजात्रा', 'Ghode Jatra'], mother: ['मातातीर्थ औंसी (आमाको मुख हेर्ने दिन)', 'Matatirtha Aunsi (Mother’s Day)'], newyear: ['नयाँ वर्ष', 'Nepali New Year'], loktantra: ['लोकतन्त्र दिवस', 'Loktantra Diwas'], republic: ['गणतन्त्र दिवस', 'Republic Day'], ropain: ['असार १५ (धान दिवस)', 'Asar 15 (Paddy Day)'], sauneSan: ['साउने सङ्क्रान्ति', 'Saune Sankranti'], constitution: ['संविधान दिवस', 'Constitution Day'], prithvi: ['पृथ्वी जयन्ती', 'Prithvi Jayanti'], maghe: ['माघे सङ्क्रान्ति', 'Maghe Sankranti'], martyrs: ['शहीद दिवस', 'Martyrs’ Day'], democracy: ['प्रजातन्त्र दिवस', 'Democracy Day'] };
const SITES = [['Onlinekhabar', 'https://www.onlinekhabar.com'], ['Setopati', 'https://www.setopati.com'], ['Ekantipur', 'https://ekantipur.com'], ['Ratopati', 'https://www.ratopati.com'], ['Gorkhapatra', 'https://gorkhapatraonline.com'], ['BBC Nepali', 'https://www.bbc.com/nepali'], ['The Kathmandu Post', 'https://kathmandupost.com'], ['Nepal News', 'https://english.nepalnews.com']];
const WDAY = { ne: 'आइत,सोम,मङ्गल,बुध,बिही,शुक्र,शनि', hi: 'रवि,सोम,मंगल,बुध,गुरु,शुक्र,शनि', rn: 'Aait,Som,Mangal,Budha,Bihi,Sukra,Sani', en: 'Sun,Mon,Tue,Wed,Thu,Fri,Sat' };
