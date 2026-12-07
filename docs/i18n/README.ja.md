<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Cakely のアイコン">

# Cakely

**Mac のディスクを何が使っているかを見て、容量を取り戻しましょう。**

高速なネイティブ macOS ディスク容量アナライザ。サイズ順のフォルダリスト、ブロックマップ、円グラフを、落ち着いたひとつのウインドウにまとめました。

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#動作環境)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#動作環境)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#ソースからビルド)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#言語)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
**日本語** ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="フォルダリストとブロックマップを表示している Cakely">

</div>

## Cakely を選ぶ理由

ディスクがいっぱいなのに、macOS には「システムデータ: 200 GB」としか表示されない。Cakely はディスクや任意のフォルダを数秒でスキャンし、容量がどこに使われているかをファイル単位まで正確に表示します。タブもウィザードも、有料版への誘導もありません。

- **ひとつのウインドウに 3 つの表示。** 上にはサイズ順のフォルダ、下には**ブロックマップ**か**円グラフ**。境界線をドラッグすれば、どちらも広く表示できます。
- **クリックひとつで奥へ。** リストのフォルダ、ブロック、円グラフの扇形をクリックすると開きます。各フォルダの行には中の大きな項目がすでに表示されるので、手探りで開くことはほとんどありません。
- **ごちゃごちゃしない。** 何百もの小さなファイルは、読めない点の集まりではなく、ひとつの「ほか N 件」ブロックにまとめられます。`rust › target › release › deps` のように子がひとつしかない階層は自動で飛ばします。
- **安全に片付け。** 行にポインタを合わせて → *ゴミ箱に入れる*。すべてゴミ箱に入るので、あとで気が変わっても大丈夫です。
- **次回はすぐに開く。** すべてのディスクとフォルダの前回のスキャンは Mac 内に保存されるので、再起動後もすぐに結果が表示され、再スキャンは必要なときだけで済みます。
- **正直な数字。** ハードリンクは 1 回だけ数え、スパースファイルは実際の使用量で数えます。ダウンロードされていない iCloud ファイルには印が付き、macOS が読み取りを許可しなかったフォルダはアクセスを許可する方法のヒント付きで表示されます。誰にも見えない領域（システム、スナップショット）は別に表示されます。
- **速い。** `getattrlistbulk(2)` をベースにしたマルチスレッドのスキャナで、数百万個のファイルがあるホームフォルダも約 30 秒です。
- **自分好みに。** ライト、ダーク、システムに合わせるテーマ、6 色のアクセントカラー、11 の言語。アカウント不要、ネットワーク不使用、テレメトリなし。

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="円グラフ表示">
<img src="../screenshots/light.png" width="49%" alt="ライトテーマ">
</div>

## ダウンロード

Cakely は**無料**です。広告、サブスクリプション、App 内課金はありません。

[Releases](../../../../releases) ページから `Cakely.dmg` をダウンロードしてください。Apple シリコンと Intel の両方に対応したユニバーサル版です。Cakely で空き容量が増えたら、寄付で開発を応援していただけるとうれしいです。

## 動作環境

- macOS 14 Sonoma 以降
- Apple シリコンまたは Intel 搭載の Mac（ユニバーサルバイナリ）

## 言語

English、Русский、Español、Français、Deutsch、Português (Brasil)、简体中文、日本語、हिन्दी、العربية、עברית。
Cakely は macOS の言語に合わせて表示されます。**設定 → 言語** で選ぶこともできます。アラビア語とヘブライ語は右から左のレイアウトになります。

不自然な翻訳を見つけたら、[`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) を編集してプルリクエストを送ってください。

## ソースからビルド

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

ユニバーサルインストーラ（`Installer/Cakely.dmg`）をビルドするには:

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## 仕組み

| 部分 | ファイル |
|---|---|
| スキャナ — `getattrlistbulk(2)` を使うワーカープール、ハードリンクの重複排除、割り当てサイズ、シンボリックリンクはたどらない | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| ツリーモデルと書式設定 | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| 保存したスキャン — コンパクトなバイナリ形式、LZFSE 圧縮 | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| ブロックマップ — squarified ツリーマップ、「ほか N 件」のグループ化 | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| 円グラフ — サンバーストのリング | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| フォルダリスト、パスバー、ステータス行 | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| App の状態、スキャン、ゴミ箱、サンドボックスのブックマーク | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely は App Sandbox の中で動作します。標準の macOS フォルダ選択画面で選んだものだけを読み取り、その許可はセキュリティスコープ付きブックマークで記憶します。起動ディスク全体をスキャンするには、システム設定 → プライバシーとセキュリティ で**フルディスクアクセス**を許可してください。

調査とアーキテクチャの詳しいメモは [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md) にあります。

## プライバシー

すべてはあなたの Mac の中にとどまります。Cakely はネットワーク通信を一切行わず、解析ツールもなく、アカウントも不要です。保存したスキャンは App 専用のコンテナに置かれ、**設定 → データ** で削除できます。

## コントリビュート

バグ報告やプルリクエストを歓迎します。特に翻訳とアクセシビリティの改善は大歓迎です。UI はシンプルに保ってください。ボタンは少なく、言葉はわかりやすく。

## ライセンス

Cakely のソースコードは**閲覧できますが、オープンソースではありません**。コードを読んだり改善を提案したりすることはできますが、コピー、改変、再配布、独自ビルドの公開はできません。All rights reserved。詳しくは [LICENSE](../../LICENSE) をご覧ください。
