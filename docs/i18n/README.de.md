<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Cakely-Symbol">

# Cakely

**Sehen, was den Speicher Ihres Mac auffrisst – und den Platz zurückholen.**

Ein schneller, nativer Speicherplatz-Analysator für macOS: eine sortierte Ordnerliste, eine Blockkarte und ein Kreisdiagramm, alles in einem ruhigen Fenster.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#systemvoraussetzungen)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#systemvoraussetzungen)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#aus-dem-quellcode-bauen)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#sprachen)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
**Deutsch** ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely mit einer Ordnerliste und einer Blockkarte">

</div>

## Warum Cakely

Der Speicher ist voll, und macOS meldet „Systemdaten: 200 GB“. Cakely scannt ein Laufwerk oder einen beliebigen Ordner in Sekunden und zeigt genau, wohin der Platz verschwunden ist – bis hinunter zur einzelnen Datei. Ohne Tabs, ohne Assistenten, ohne Upsells.

- **Ein Fenster, drei Ansichten.** Oben die Ordner nach Größe sortiert, darunter eine **Blockkarte** oder ein **Kreisdiagramm**. Mit dem Trennbalken lässt sich der Platz beliebig aufteilen.
- **Ein Klick führt tiefer.** Ein Klick auf einen Ordner in der Liste, einen Block oder ein Segment öffnet ihn. Jede Ordnerzeile zeigt bereits ihre größten Objekte – blind geöffnet wird kaum noch etwas.
- **Kein Rauschen.** Hunderte winziger Dateien werden zu einem einzigen Block „N weitere“ zusammengefasst statt zu einer Wolke unlesbarer Punkte. Ketten aus einzelnen Unterordnern wie `rust › target › release › deps` werden automatisch übersprungen.
- **Sicher aufräumen.** Zeiger auf eine Zeile bewegen → *In den Papierkorb legen*. Alles landet im Papierkorb, die Entscheidung lässt sich also jederzeit rückgängig machen.
- **Beim nächsten Mal sofort da.** Der letzte Scan jedes Laufwerks und Ordners wird lokal gesichert. Nach einem Neustart ist das Ergebnis sofort zu sehen, neu gescannt wird nur bei Bedarf.
- **Ehrliche Zahlen.** Harte Links werden einmal gezählt, Sparse-Dateien nach tatsächlicher Belegung, nicht geladene iCloud-Dateien werden markiert, Ordner ohne Lesezugriff werden mit einem Hinweis zur Freigabe aufgelistet, und der Platz, den niemand sieht (System, Schnappschüsse), wird separat ausgewiesen.
- **Schnell.** Ein Multithread-Scanner auf Basis von `getattrlistbulk(2)` – ein Benutzerordner mit Millionen Dateien in etwa einer halben Minute.
- **Ganz nach Wunsch.** Helles, dunkles oder System-Design, sechs Akzentfarben, 11 Sprachen. Kein Account, kein Netzwerk, keine Telemetrie.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="Kreisdiagramm-Ansicht">
<img src="../screenshots/light.png" width="49%" alt="Helles Design">
</div>

## Download

Cakely ist **kostenlos** – ohne Werbung, ohne Abo und ohne In-App-Käufe.

Laden Sie `Cakely.dmg` auf der Seite [Releases](../../../../releases) herunter – ein universelles Build für Apple Silicon und Intel. Wenn Cakely Ihnen geholfen hat, Speicherplatz freizugeben, können Sie die Entwicklung mit einer Spende unterstützen.

## Systemvoraussetzungen

- macOS 14 Sonoma oder neuer
- Mac mit Apple Silicon oder Intel (Universal Binary)

## Sprachen

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
Cakely übernimmt die Sprache von macOS; alternativ lässt sich eine Sprache unter **Einstellungen → Sprache** wählen. Arabisch und Hebräisch werden von rechts nach links dargestellt.

Eine holprige Übersetzung entdeckt? Einfach [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) bearbeiten und einen Pull Request öffnen.

## Aus dem Quellcode bauen

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

Universelles Installationsprogramm bauen (`Installer/Cakely.dmg`):

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## Funktionsweise

| Teil | Datei |
|---|---|
| Scanner – Worker-Pool über `getattrlistbulk(2)`, Deduplizierung harter Links, belegte Größen, symbolische Links werden nicht verfolgt | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| Baummodell und Formatierung | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| Gesicherte Scans – kompaktes Binärformat, LZFSE-komprimiert | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| Blockkarte – Squarified Treemap, Gruppierung „N weitere“ | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| Kreisdiagramm – Sunburst-Ringe | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| Ordnerliste, Pfadleiste, Statuszeile | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| App-Status, Scannen, Papierkorb, Sandbox-Lesezeichen | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely läuft in der App-Sandbox. Die App liest nur, was im standardmäßigen Ordnerauswahldialog von macOS ausgewählt wurde, und merkt sich diese Berechtigung mit einem Security-Scoped Bookmark. Um das gesamte Startvolume zu scannen, unter Systemeinstellungen → Datenschutz & Sicherheit den **Festplattenvollzugriff** erlauben.

Die vollständigen Recherche- und Architekturnotizen stehen in [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## Datenschutz

Alles bleibt auf dem Mac. Cakely sendet keine Netzwerkanfragen, enthält keine Analysefunktionen und benötigt keinen Account. Gesicherte Scans liegen im eigenen Container der App und können unter **Einstellungen → Daten** gelöscht werden.

## Mitmachen

Fehlerberichte und Pull Requests sind willkommen – besonders Übersetzungen und Verbesserungen der Bedienungshilfen. Bitte die Oberfläche einfach halten: weniger Tasten, klare Worte.

## Lizenz

Der Quellcode von Cakely ist **einsehbar, aber nicht Open Source**. Sie dürfen ihn lesen und Beiträge einreichen, aber nicht kopieren, verändern, weitergeben oder eigene Builds veröffentlichen. Alle Rechte vorbehalten – siehe [LICENSE](../../LICENSE).
