<div align="center">

<img src="docs/assets/icon-256.png" width="128" height="128" alt="Cakely icon">

# Cakely

**See what is eating your Mac's disk — and get the space back.**

A fast, native macOS disk-space analyzer: a sorted folder list, a map of blocks and a pie chart, all in one calm window.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#requirements)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#building-from-source)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#languages)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

**English** ·
[Русский](docs/i18n/README.ru.md) ·
[Español](docs/i18n/README.es.md) ·
[Français](docs/i18n/README.fr.md) ·
[Deutsch](docs/i18n/README.de.md) ·
[Português](docs/i18n/README.pt-BR.md) ·
[简体中文](docs/i18n/README.zh-Hans.md) ·
[日本語](docs/i18n/README.ja.md) ·
[हिन्दी](docs/i18n/README.hi.md) ·
[العربية](docs/i18n/README.ar.md) ·
[עברית](docs/i18n/README.he.md)

<img src="docs/screenshots/blocks.png" width="860" alt="Cakely showing a folder list and a map of blocks">

</div>

## Why Cakely

Your disk is full and macOS says “System Data: 200 GB”. Cakely scans a disk or any folder in seconds and shows exactly where the space went — down to the file — without tabs, wizards or upsells.

- **One window, three views.** Folders sorted by size on top; below, a **map of blocks** or a **pie chart**. Drag the divider to give either more room.
- **One click to go deeper.** Click a folder in the list, a block or a slice to open it. Each folder row already shows its biggest items, so you rarely open things blindly.
- **No noise.** Hundreds of tiny files are merged into one “N more” block instead of a cloud of unreadable specks. Single-child chains like `rust › target › release › deps` are skipped automatically.
- **Clean up safely.** Hover a row → *Move to Trash*. Everything goes to the Trash, so you can still change your mind.
- **Opens instantly next time.** The last scan of every disk and folder is saved locally, so after a restart you see the result immediately and rescan only when you want to.
- **Honest numbers.** Hard links are counted once, sparse files by real usage, iCloud files that are not downloaded are marked, folders macOS would not let us read are listed with a hint on how to grant access, and the space nobody can see (system, snapshots) is reported separately.
- **Fast.** A multi-threaded scanner built on `getattrlistbulk(2)` — a home folder with millions of files in about half a minute.
- **Yours.** Light, dark or system theme, six accent colours, 11 languages. No account, no network, no telemetry.

<div align="center">
<img src="docs/screenshots/pie.png" width="49%" alt="Pie chart view">
<img src="docs/screenshots/light.png" width="49%" alt="Light theme">
</div>

## Download

Cakely is **free** — no ads, no subscriptions, no in-app purchases.

Download `Cakely.dmg` from the [Releases](../../releases) page — one universal build for Apple Silicon and Intel. If Cakely saved you some space, you can support its development with a donation.

## Requirements

- macOS 14 Sonoma or newer
- Apple Silicon or Intel Mac (universal binary)

## Languages

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
Cakely follows your macOS language; you can also pick one in **Settings → Language**. Arabic and Hebrew use a right-to-left layout.

Spotted a clumsy translation? Edit [`Prototype/Sources/Localizable.xcstrings`](Prototype/Sources/Localizable.xcstrings) and open a pull request.

## Building from source

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

Build the universal installer (`Installer/Cakely.dmg`):

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## How it works

| Part | File |
|---|---|
| Scanner — worker pool over `getattrlistbulk(2)`, hard-link de-duplication, allocated sizes, no symlink following | [`Scanner.swift`](Prototype/Sources/Scanner.swift) |
| Tree model and formatting | [`Models.swift`](Prototype/Sources/Models.swift) |
| Saved scans — compact binary format, LZFSE-compressed | [`ScanStore.swift`](Prototype/Sources/ScanStore.swift) |
| Map of blocks — squarified treemap, “N more” grouping | [`TreemapView.swift`](Prototype/Sources/TreemapView.swift) |
| Pie chart — sunburst rings | [`SunburstView.swift`](Prototype/Sources/SunburstView.swift) |
| Folder list, path bar, status line | [`ExplorerView.swift`](Prototype/Sources/ExplorerView.swift) |
| App state, scanning, Trash, sandbox bookmarks | [`AppModel.swift`](Prototype/Sources/AppModel.swift) |

Cakely runs in the App Sandbox. It only reads what you choose in the standard macOS folder picker and remembers that permission with a security-scoped bookmark. To scan the whole startup disk, grant **Full Disk Access** in System Settings → Privacy & Security.

The full research and architecture notes are in [`docs/phase-1-research-architecture.md`](docs/phase-1-research-architecture.md).

## Privacy

Everything stays on your Mac. Cakely makes no network requests, has no analytics and needs no account. Saved scans live in the app's own container and can be deleted in **Settings → Data**.

## Contributing

Bug reports and pull requests are welcome — especially translations and accessibility fixes. Please keep the UI simple: fewer buttons, plain words.

## License

Cakely is **source-available, not open source**. You may read the code and send contributions, but you may not copy, modify, redistribute or publish builds of it. All rights reserved — see [LICENSE](LICENSE).
