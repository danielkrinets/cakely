<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Cakely 图标">

# Cakely

**看看是什么占满了 Mac 的磁盘，然后把空间拿回来。**

一款快速的原生 macOS 磁盘空间分析工具：按大小排序的文件夹列表、方块图和饼图，都在一个简洁的窗口里。

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#系统要求)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#系统要求)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#从源代码构建)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#语言)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
[Español](README.es.md) ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
**简体中文** ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely 显示文件夹列表和方块图">

</div>

## 为什么选择 Cakely

磁盘满了，macOS 却只告诉你“系统数据：200 GB”。Cakely 几秒钟就能扫描一个磁盘或任意文件夹，准确显示空间都去了哪里——细到每个文件。没有标签页，没有向导，也没有付费推销。

- **一个窗口，三种视图。** 上方是按大小排序的文件夹，下方是**方块图**或**饼图**。拖移分隔线即可调整两部分的大小。
- **点一下就能深入。** 点按列表中的文件夹、方块或扇区即可打开它。每一行文件夹都会直接显示其中最大的项目，所以你很少需要盲目地打开。
- **没有杂乱。** 成百上千的小文件会合并成一个“还有 N 项”方块，而不是一堆看不清的小点。像 `rust › target › release › deps` 这样只有一个子项的层级会被自动跳过。
- **安全清理。** 将指针移到某一行 → *移到废纸篓*。所有内容都会进入废纸篓，你随时可以反悔。
- **下次秒开。** 每个磁盘和文件夹的上次扫描结果都保存在本地，重新启动后立即就能看到结果，想重新扫描时再扫描。
- **数字真实。** 硬链接只计算一次，稀疏文件按实际占用计算，未下载的 iCloud 文件会有标记，macOS 不允许读取的文件夹会列出来并提示如何授予访问权限，谁都看不到的空间（系统、快照）会单独显示。
- **快。** 基于 `getattrlistbulk(2)` 的多线程扫描器——包含数百万个文件的个人文件夹，大约半分钟就能扫完。
- **随你喜欢。** 浅色、深色或跟随系统主题，六种强调色，11 种语言。无需账户，不联网，不收集数据。

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="饼图视图">
<img src="../screenshots/light.png" width="49%" alt="浅色主题">
</div>

## 下载

Cakely **完全免费**：没有广告、没有订阅，也没有 App 内购买。

请在 [Releases](../../../../releases) 页面下载 `Cakely.dmg`——同一个通用版本同时支持 Apple 芯片和 Intel。如果 Cakely 帮你腾出了空间，欢迎通过捐赠支持开发。

## 系统要求

- macOS 14 Sonoma 或更高版本
- 搭载 Apple 芯片或 Intel 处理器的 Mac（通用二进制）

## 语言

English、Русский、Español、Français、Deutsch、Português (Brasil)、简体中文、日本語、हिन्दी、العربية、עברית。
Cakely 会跟随你的 macOS 语言；你也可以在 **设置 → 语言** 中选择。阿拉伯语和希伯来语使用从右到左的布局。

发现翻译不够自然？请编辑 [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) 并提交拉取请求。

## 从源代码构建

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

构建通用安装包（`Installer/Cakely.dmg`）：

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## 工作原理

| 部分 | 文件 |
|---|---|
| 扫描器——基于 `getattrlistbulk(2)` 的工作线程池，硬链接去重，按实际分配大小计算，不跟随符号链接 | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| 树形模型与格式化 | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| 存储的扫描——紧凑的二进制格式，LZFSE 压缩 | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| 方块图——squarified 矩形树图，“还有 N 项”分组 | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| 饼图——旭日图圆环 | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| 文件夹列表、路径栏、状态栏 | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| App 状态、扫描、废纸篓、沙盒书签 | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely 在 App 沙盒中运行。它只读取你在标准 macOS 文件夹选择器中选择的内容，并通过安全范围书签记住这项权限。要扫描整个启动磁盘，请在“系统设置”→“隐私与安全性”中授予**完全磁盘访问权限**。

完整的研究与架构说明请参阅 [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md)。

## 隐私

所有内容都留在你的 Mac 上。Cakely 不发送任何网络请求，没有分析统计，也不需要账户。存储的扫描保存在 App 自己的容器中，可以在 **设置 → 数据** 中删除。

## 参与贡献

欢迎提交错误报告和拉取请求，尤其是翻译和辅助功能方面的改进。请让界面保持简单：更少的按钮，更直白的文字。

## 许可证

Cakely 的源代码**公开可读，但不是开源软件**。你可以阅读代码并提交贡献，但不得复制、修改、再分发或发布自己的构建版本。保留所有权利——详见 [LICENSE](../../LICENSE)。
