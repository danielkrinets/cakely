<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Cakely आइकन">

# Cakely

**देखें कि आपके Mac की डिस्क कौन भर रहा है — और जगह वापस पाएँ।**

macOS के लिए एक तेज़, नेटिव डिस्क-स्पेस एनालाइज़र: साइज़ के क्रम में फ़ोल्डर की लिस्ट, ब्लॉक का मैप और पाई चार्ट — सब एक शांत विंडो में।

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#सिस्टम-ज़रूरतें)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#सिस्टम-ज़रूरतें)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#सोर्स-से-बिल्ड-करें)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#भाषाएँ)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
**हिन्दी** ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely में फ़ोल्डर की लिस्ट और ब्लॉक का मैप">

</div>

## Cakely क्यों

आपकी डिस्क भर गई है और macOS बस इतना बताता है: “सिस्टम डेटा: 200 GB”। Cakely किसी डिस्क या किसी भी फ़ोल्डर को कुछ ही सेकंड में स्कैन करता है और ठीक-ठीक दिखाता है कि जगह कहाँ गई — एक-एक फ़ाइल तक। न टैब, न विज़ार्ड, न पैसे वाले ऑफ़र।

- **एक विंडो, तीन व्यू।** ऊपर साइज़ के क्रम में फ़ोल्डर; नीचे **ब्लॉक का मैप** या **पाई चार्ट**। किसी भी हिस्से को ज़्यादा जगह देने के लिए बीच की लाइन को ड्रैग करें।
- **एक क्लिक में अंदर।** लिस्ट में किसी फ़ोल्डर, किसी ब्लॉक या पाई के किसी हिस्से पर क्लिक करके उसे खोलें। हर फ़ोल्डर की लाइन में पहले से उसके सबसे बड़े आइटम दिखते हैं, इसलिए अंदाज़े से कुछ खोलने की ज़रूरत कम ही पड़ती है।
- **कोई गड़बड़ नहीं।** सैकड़ों छोटी फ़ाइलें बिखरे हुए बिंदुओं की जगह एक “N और” ब्लॉक में जोड़ दी जाती हैं। `rust › target › release › deps` जैसी एक-एक सबफ़ोल्डर वाली चेन अपने-आप छोड़ दी जाती है।
- **सुरक्षित सफ़ाई।** किसी लाइन पर पॉइंटर ले जाएँ → *ट्रैश में ले जाएँ*। सब कुछ ट्रैश में जाता है, इसलिए आप बाद में भी अपना फ़ैसला बदल सकते हैं।
- **अगली बार तुरंत खुलता है।** हर डिस्क और फ़ोल्डर का पिछला स्कैन इसी Mac पर सेव रहता है, इसलिए रीस्टार्ट के बाद नतीजा तुरंत दिखता है और दोबारा स्कैन तभी होता है जब आप चाहें।
- **सही आँकड़े।** हार्ड लिंक एक ही बार गिने जाते हैं, स्पार्स फ़ाइलें असल इस्तेमाल के हिसाब से, डाउनलोड न हुई iCloud फ़ाइलों पर निशान होता है, जिन फ़ोल्डर को macOS ने पढ़ने नहीं दिया वे ऐक्सेस देने के तरीके के साथ दिखाए जाते हैं, और जो जगह किसी को नहीं दिखती (सिस्टम, स्नैपशॉट) उसे अलग से बताया जाता है।
- **तेज़।** `getattrlistbulk(2)` पर बना मल्टी-थ्रेडेड स्कैनर — लाखों फ़ाइलों वाला होम फ़ोल्डर लगभग आधे मिनट में।
- **आपके हिसाब से।** लाइट, डार्क या सिस्टम थीम, छह ऐक्सेंट रंग, 11 भाषाएँ। न अकाउंट, न नेटवर्क, न टेलीमेट्री।

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="पाई चार्ट व्यू">
<img src="../screenshots/light.png" width="49%" alt="लाइट थीम">
</div>

## डाउनलोड

Cakely **मुफ़्त** है — कोई विज्ञापन, सब्सक्रिप्शन या इन-ऐप ख़रीदारी नहीं।

[Releases](../../../../releases) पेज से `Cakely.dmg` डाउनलोड करें — Apple Silicon और Intel दोनों के लिए एक ही यूनिवर्सल बिल्ड। अगर Cakely ने आपकी जगह खाली करने में मदद की, तो आप दान देकर इसके विकास में सहयोग कर सकते हैं।

## सिस्टम ज़रूरतें

- macOS 14 Sonoma या उसके बाद का वर्ज़न
- Apple सिलिकॉन या Intel वाला Mac (यूनिवर्सल बाइनरी)

## भाषाएँ

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית।
Cakely आपके macOS की भाषा अपनाता है; आप **सेटिंग्ज़ → भाषा** में कोई और भाषा भी चुन सकते हैं। अरबी और हिब्रू में लेआउट दाएँ से बाएँ होता है।

कोई अटपटा अनुवाद दिखा? [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) में बदलाव करें और पुल रिक्वेस्ट भेजें।

## सोर्स से बिल्ड करें

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

यूनिवर्सल इंस्टॉलर (`Installer/Cakely.dmg`) बिल्ड करें:

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## यह कैसे काम करता है

| हिस्सा | फ़ाइल |
|---|---|
| स्कैनर — `getattrlistbulk(2)` पर वर्कर पूल, हार्ड लिंक की डुप्लिकेट गिनती नहीं, असल में लिया गया साइज़, सिमलिंक फ़ॉलो नहीं किए जाते | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| ट्री मॉडल और फ़ॉर्मैटिंग | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| सेव किए गए स्कैन — छोटा बाइनरी फ़ॉर्मैट, LZFSE से कंप्रेस्ड | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| ब्लॉक का मैप — squarified ट्रीमैप, “N और” ग्रुपिंग | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| पाई चार्ट — सनबर्स्ट रिंग | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| फ़ोल्डर लिस्ट, पाथ बार, स्टेटस लाइन | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| ऐप की स्थिति, स्कैनिंग, ट्रैश, सैंडबॉक्स बुकमार्क | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely, App Sandbox में चलता है। यह सिर्फ़ वही पढ़ता है जो आप macOS के सामान्य फ़ोल्डर पिकर में चुनते हैं, और उस अनुमति को security-scoped बुकमार्क से याद रखता है। पूरी स्टार्टअप डिस्क स्कैन करने के लिए, सिस्टम सेटिंग्ज़ → गोपनीयता और सुरक्षा में **पूर्ण डिस्क ऐक्सेस** दें।

रिसर्च और आर्किटेक्चर के पूरे नोट्स [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md) में हैं।

## गोपनीयता

सब कुछ आपके Mac पर ही रहता है। Cakely कोई नेटवर्क रिक्वेस्ट नहीं भेजता, कोई एनालिटिक्स नहीं रखता और उसे किसी अकाउंट की ज़रूरत नहीं। सेव किए गए स्कैन ऐप के अपने कंटेनर में रहते हैं और **सेटिंग्ज़ → डेटा** में डिलीट किए जा सकते हैं।

## योगदान

बग रिपोर्ट और पुल रिक्वेस्ट का स्वागत है — ख़ासकर अनुवाद और ऐक्सेसिबिलिटी से जुड़े सुधारों का। कृपया UI को आसान रखें: कम बटन, सीधे शब्द।

## लाइसेंस

Cakely का कोड **पढ़ने के लिए उपलब्ध है, लेकिन यह ओपन सोर्स नहीं है**। आप कोड पढ़ सकते हैं और सुधार भेज सकते हैं, लेकिन इसे कॉपी, बदल, दोबारा बाँट या अपने बिल्ड प्रकाशित नहीं कर सकते। सर्वाधिकार सुरक्षित — देखें [LICENSE](../../LICENSE)।
