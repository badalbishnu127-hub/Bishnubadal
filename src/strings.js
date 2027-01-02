// UI words. Each row: [Nepali, romanized Nepali, Hindi, English]. Other languages are translated from English when chosen.
const W = {
tag:['हात र कुण्डली, एकै ठाउँमा','Haat ra kundali, ekai thau ma','हाथ और कुंडली, एक ही जगह','Your palm and your birth chart, read together'],
home:['गृह','Ghar','होम','Home'], kundali:['कुण्डली','Kundali','कुंडली','Kundali'], hand:['हात','Haat','हाथ','Palm'], reading:['फल','Fal','फल','Reading'], me:['म','Ma','मैं','Me'], admin:['एडमिन','Admin','एडमिन','Admin'],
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
