<div dir="rtl">

<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="הסמל של Cakely">

# Cakely

**גלו מה אוכל את הדיסק של ה־Mac שלכם — וקבלו את המקום בחזרה.**

כלי מהיר ונייטיב ל־macOS לניתוח שטח הדיסק: רשימת תיקיות ממוינת לפי גודל, מפת בלוקים ותרשים עוגה — הכול בחלון אחד ורגוע.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#דרישות)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#דרישות)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#בנייה-מקוד-המקור)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#שפות)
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
[العربية](README.ar.md) ·
**עברית**

<img src="../screenshots/blocks.png" width="860" alt="Cakely מציג רשימת תיקיות ומפת בלוקים">

</div>

## למה Cakely

הדיסק מלא, ו־macOS מראה ״נתוני מערכת: 200 ג״ב״. Cakely סורק דיסק או כל תיקייה בתוך שניות ומראה בדיוק לאן הלך המקום — עד לרמת הקובץ הבודד — בלי כרטיסיות, בלי אשפים ובלי הצעות רכישה.

- **חלון אחד, שלוש תצוגות.** למעלה התיקיות ממוינות לפי גודל; למטה **מפת בלוקים** או **תרשים עוגה**. גררו את המפריד כדי לתת לאחד מהם יותר מקום.
- **לחיצה אחת כדי להעמיק.** לחצו על תיקייה ברשימה, על בלוק או על פלח כדי לפתוח אותה. כל שורת תיקייה כבר מראה את הפריטים הגדולים ביותר שבה, כך שכמעט אף פעם לא פותחים משהו בעיניים עצומות.
- **בלי רעש.** מאות קבצים זעירים מתאחדים לבלוק אחד ״עוד N״ במקום ענן של נקודות שאי אפשר לקרוא. שרשראות של תיקייה יחידה בתוך תיקייה, כמו `rust › target › release › deps`, מדולגות אוטומטית.
- **ניקוי בטוח.** העבירו את הסמן מעל שורה ← *העבר לפח*. הכול עובר לפח, כך שתמיד אפשר להתחרט.
- **נפתח מיד בפעם הבאה.** הסריקה האחרונה של כל דיסק ותיקייה נשמרת מקומית, כך שאחרי הפעלה מחדש רואים את התוצאה מיד וסורקים שוב רק כשרוצים.
- **מספרים כנים.** קישורים קשיחים נספרים פעם אחת, קבצים דלילים לפי השימוש האמיתי, קובצי iCloud שלא הורדו מסומנים, תיקיות ש־macOS לא אפשר לקרוא מופיעות ברשימה עם הסבר איך לתת גישה, והשטח שאף אחד לא רואה (מערכת, תמונות מצב) מוצג בנפרד.
- **מהיר.** סורק מרובה תהליכונים שבנוי על `getattrlistbulk(2)` — תיקיית בית עם מיליוני קבצים בתוך כחצי דקה.
- **שלכם.** ערכת נושא בהירה, כהה או בהתאם למערכת, שישה צבעי הדגשה, 11 שפות. בלי חשבון, בלי רשת, בלי טלמטריה.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="תצוגת תרשים עוגה">
<img src="../screenshots/light.png" width="49%" alt="ערכת נושא בהירה">
</div>

## הורדה

Cakely **חינמי** — בלי פרסומות, בלי מנויים ובלי רכישות בתוך האפליקציה.

הורידו את `Cakely.dmg` מדף ה-[Releases](../../../../releases) — גרסה אוניברסלית אחת ל-Apple Silicon ול-Intel. אם Cakely עזר לכם לפנות מקום, אפשר לתמוך בפיתוח בתרומה.

## דרישות

- macOS 14 Sonoma ואילך
- Mac עם Apple Silicon או Intel (קובץ בינארי אוניברסלי)

## שפות

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
Cakely משתמש בשפה של macOS שלכם; אפשר גם לבחור שפה ב־**הגדרות ← שפה**. ערבית ועברית מוצגות מימין לשמאל.

מצאתם תרגום מסורבל? ערכו את [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) ופתחו pull request.

## בנייה מקוד המקור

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

בניית מתקין אוניברסלי (`Installer/Cakely.dmg`):

<div dir="ltr">

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

</div>

## איך זה עובד

| חלק | קובץ |
|---|---|
| סורק — מאגר תהליכונים מעל `getattrlistbulk(2)`, ביטול כפילויות של קישורים קשיחים, גודל מוקצה בפועל, בלי מעקב אחרי קישורים סמליים | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| מודל העץ ועיצוב הנתונים | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| סריקות שמורות — פורמט בינארי קומפקטי, דחוס ב־LZFSE | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| מפת בלוקים — squarified treemap, קיבוץ ״עוד N״ | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| תרשים עוגה — טבעות sunburst | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| רשימת תיקיות, סרגל נתיב, שורת מצב | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| מצב היישום, סריקה, פח, סימניות sandbox | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely פועל בתוך App Sandbox. הוא קורא רק את מה שבחרתם בחלון בחירת התיקיות הרגיל של macOS, וזוכר את ההרשאה הזו בעזרת security-scoped bookmark. כדי לסרוק את כל דיסק האתחול, הפעילו **גישה מלאה לדיסק** ב־הגדרות המערכת ← פרטיות ואבטחה.

הערות המחקר והארכיטקטורה המלאות נמצאות ב־[`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## פרטיות

הכול נשאר ב־Mac שלכם. Cakely לא שולח בקשות רשת, לא אוסף נתוני שימוש ולא צריך חשבון. סריקות שמורות נשמרות במכל (container) של היישום עצמו, ואפשר למחוק אותן ב־**הגדרות ← נתונים**.

## תרומה לפרויקט

דיווחי באגים ו־pull requests יתקבלו בברכה — במיוחד תרגומים ותיקוני נגישות. בבקשה שמרו על ממשק פשוט: פחות כפתורים, מילים פשוטות.

## רישיון

הקוד של Cakely **פתוח לקריאה, אבל הוא לא קוד פתוח**. מותר לקרוא את הקוד ולשלוח תרומות, אבל אסור להעתיק, לשנות, להפיץ או לפרסם גרסאות משלכם. כל הזכויות שמורות — ראו [LICENSE](../../LICENSE).

</div>
