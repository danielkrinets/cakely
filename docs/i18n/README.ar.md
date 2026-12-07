<div dir="rtl">

<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="أيقونة Cakely">

# Cakely

**اعرف ما الذي يستهلك قرص جهاز Mac — واستعِد المساحة.**

أداة سريعة وأصلية لتحليل مساحة القرص على macOS: قائمة مجلدات مرتبة حسب الحجم، وخريطة من الكتل، ومخطط دائري، كلها في نافذة واحدة هادئة.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#المتطلبات)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#المتطلبات)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#البناء-من-المصدر)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#اللغات)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
**العربية** ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely يعرض قائمة مجلدات وخريطة من الكتل">

</div>

## لماذا Cakely

قرصك ممتلئ وmacOS يقول «بيانات النظام: 200 غ.ب». يفحص Cakely قرصًا أو أي مجلد في ثوانٍ ويُظهر بالضبط أين ذهبت المساحة — حتى مستوى الملف الواحد — دون علامات تبويب أو معالجات أو عروض شراء مزعجة.

- **نافذة واحدة، ثلاثة عروض.** المجلدات مرتبة حسب الحجم في الأعلى، وفي الأسفل **خريطة من الكتل** أو **مخطط دائري**. اسحب الفاصل لتمنح أيًّا منهما مساحة أكبر.
- **نقرة واحدة للتعمق أكثر.** انقر على مجلد في القائمة أو على كتلة أو شريحة لفتحه. يعرض كل صف مجلد أكبر العناصر داخله مسبقًا، فنادرًا ما تفتح شيئًا دون أن تعرف ما فيه.
- **بلا ضجيج.** تُجمع مئات الملفات الصغيرة في كتلة واحدة «N أخرى» بدلًا من سحابة من النقاط غير المقروءة. ويتم تخطي السلاسل التي تحتوي على مجلد فرعي واحد فقط مثل `rust › target › release › deps` تلقائيًا.
- **تنظيف آمن.** مرّر المؤشر فوق صف ← *نقل إلى سلة المهملات*. كل شيء يذهب إلى سلة المهملات، لذا يمكنك دائمًا تغيير رأيك.
- **يفتح فورًا في المرة القادمة.** يُحفظ آخر فحص لكل قرص ومجلد محليًا، فبعد إعادة التشغيل ترى النتيجة مباشرة ولا تعيد الفحص إلا عندما تريد.
- **أرقام صادقة.** تُحتسب الروابط الثابتة مرة واحدة، والملفات المتفرقة حسب استخدامها الفعلي، وتُميَّز ملفات iCloud غير المنزّلة، وتُدرج المجلدات التي لم يسمح macOS بقراءتها مع تلميح حول كيفية منح الوصول، وتُعرض المساحة التي لا يراها أحد (النظام، اللقطات) بشكل منفصل.
- **سريع.** أداة فحص متعددة الخيوط مبنية على `getattrlistbulk(2)` — مجلد منزلي يضم ملايين الملفات في نحو نصف دقيقة.
- **على ذوقك.** سمة فاتحة أو داكنة أو مطابقة للنظام، وستة ألوان تمييز، و11 لغة. بلا حساب، وبلا شبكة، وبلا قياس عن بُعد.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="عرض المخطط الدائري">
<img src="../screenshots/light.png" width="49%" alt="السمة الفاتحة">
</div>

## التنزيل

Cakely **مجاني** — بلا إعلانات ولا اشتراكات ولا مشتريات داخل التطبيق.

نزّل `Cakely.dmg` من صفحة [Releases](../../../../releases) — إصدار عام واحد يعمل على Apple Silicon وIntel. إذا ساعدك Cakely على توفير المساحة، يمكنك دعم تطويره بتبرع.

## المتطلبات

- macOS 14 Sonoma أو أحدث
- جهاز Mac بمعالج Apple Silicon أو Intel (ملف ثنائي عام)

## اللغات

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
يتبع Cakely لغة macOS لديك، ويمكنك أيضًا اختيار لغة من **الإعدادات ← اللغة**. تستخدم العربية والعبرية تخطيطًا من اليمين إلى اليسار.

هل لاحظت ترجمة ركيكة؟ عدّل [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) وافتح pull request.

## البناء من المصدر

<div dir="ltr">

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

</div>

بناء أداة التثبيت العامة (`Installer/Cakely.dmg`):

<div dir="ltr">

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

</div>

## كيف يعمل

| الجزء | الملف |
|---|---|
| أداة الفحص — مجموعة خيوط عاملة فوق `getattrlistbulk(2)`، وإزالة تكرار الروابط الثابتة، والأحجام المخصصة فعليًا، ودون تتبع الروابط الرمزية | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| نموذج الشجرة والتنسيق | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| عمليات الفحص المحفوظة — تنسيق ثنائي مضغوط بضغط LZFSE | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| خريطة الكتل — treemap مربّعة، وتجميع «N أخرى» | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| المخطط الدائري — حلقات sunburst | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| قائمة المجلدات وشريط المسار وسطر الحالة | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| حالة التطبيق والفحص وسلة المهملات وإشارات العزل (sandbox bookmarks) | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

يعمل Cakely داخل App Sandbox. فهو يقرأ فقط ما تختاره في نافذة اختيار المجلد القياسية في macOS، ويتذكر هذا الإذن عبر إشارة مرجعية محددة النطاق الأمني (security-scoped bookmark). لفحص قرص بدء التشغيل بالكامل، امنح **الوصول الكامل إلى القرص** من إعدادات النظام ← الخصوصية والأمن.

ملاحظات البحث والبنية الكاملة موجودة في [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## الخصوصية

كل شيء يبقى على جهاز Mac لديك. لا يرسل Cakely أي طلبات عبر الشبكة، ولا يجمع أي تحليلات، ولا يحتاج إلى حساب. تُحفظ عمليات الفحص في حاوية التطبيق الخاصة، ويمكن حذفها من **الإعدادات ← البيانات**.

## المساهمة

نرحب بتقارير الأخطاء وطلبات pull request — خاصة الترجمات وإصلاحات إمكانية الوصول. يُرجى إبقاء الواجهة بسيطة: أزرار أقل، وكلمات واضحة.

## الترخيص

شيفرة Cakely **متاحة للاطلاع لكنها ليست مفتوحة المصدر**. يمكنك قراءة الشيفرة وإرسال المساهمات، لكن لا يجوز نسخها أو تعديلها أو إعادة توزيعها أو نشر إصدارات خاصة بك منها. جميع الحقوق محفوظة — راجع [LICENSE](../../LICENSE).

</div>
