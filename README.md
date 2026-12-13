<img src="branding/icon.png" width="88" alt="L.O.- Nero 白底黑色折页图标">

# L.O.- Nero

适用于 Apple 芯片 Mac 的简体中文办公套件。基于 LibreOffice 26.8.0.3 独立定制。

> **未公证，macOS 可能阻止打开。** 发行包只有本地签名，没有 Apple Developer ID 签名或公证。本机的 Gatekeeper 信任评估返回拒绝。文件完整性校验通过，只表示内容与发布时一致。如果设备要求可信开发者签名，请使用[官方发行版](https://www.libreoffice.org/download/download-libreoffice/)，请勿降低系统安全设置。

[下载未公证的 DMG，约 313 MB](https://github.com/cyanask/lo-nero/releases/download/v26.8.0.3-nero.1/LO-Nero-26.8.0.3-nero.1-macOS-arm64-unnotarized.dmg) · [SHA-256 校验文件](https://github.com/cyanask/lo-nero/releases/download/v26.8.0.3-nero.1/SHA256SUMS.txt) · [版本说明](https://github.com/cyanask/lo-nero/releases/tag/v26.8.0.3-nero.1)

## 界面和使用

- 启动页提供中文新建入口、最近文档和帮助，采用白底黑色折页图标。
- 文档使用单行工具栏，表格使用紧凑页签。常用操作保留中文提示。
- 应用内置简体中文资源，独立保存个人设置。新机器无需先安装 LibreOffice，也无需命令行启动。
- 使用较小的字形和文本缓存，并调整了 macOS 上资源路径检查和小图标读取。实际占用随文件、字体和机器负载而变。

## 安装

1. 在[发布页](https://github.com/cyanask/lo-nero/releases/tag/v26.8.0.3-nero.1)下载文件名包含 `arm64-unnotarized` 的 DMG。请确认使用的是 Apple 芯片 Mac。
2. 核对下载文件的 SHA-256。也可以将 DMG 与 SHA256SUMS.txt 放在同一目录，在该目录执行 `shasum -a 256 -c SHA256SUMS.txt`。
3. 打开 DMG，把 **L.O.- Nero** 拖到 **Applications**，完成复制后推出磁盘映像。已有同名应用时请先保留原件，避免覆盖。
4. 从访达打开应用。如需双击文档时使用它，请在访达的“打开方式”中选择 L.O.- Nero。安装包不主动更改其他程序的文件关联。

本版的个人设置在 `~/Library/Application Support/LO-Nero/4`。语言选项中可能显示“英语（英国）”，这是紧凑中文界面的内部语言标记。菜单与工具栏加载简体中文，不会统一改写现有文档的文字语言。系统菜单和提示的实际大小也受 macOS 设置影响。

## 验证范围

在 Apple M4、macOS 27.2.1 上从磁盘映像复制应用，推出镜像后，用空白配置验证中文首页、新建文档和新建表格。使用公开样本核对了 241 页 PDF 的文字及逐页渲染结果，以及 34 张表格各自导出的 CSV。启动并退出后再次校验应用包完整性。

尚未在第二台 Mac 上验证从浏览器下载后的首次启动。此处没有 Intel、Windows 或 Linux 安装包。

## 源码与许可

[构建方法](BUILD.md) · [对应版本的源码](SOURCES.md) · [改动和第三方声明](NOTICE.md) · [MPL 2.0](LICENSE)

仓库包含本项目的源码差异、修改后的 C++ 文件、可编辑界面资源和打包脚本。未修改的上游源码按版本提供下载地址。Sifr 图标主题及改编部分沿用 CC BY-SA 3.0，其他第三方组件保留各自许可。上游许可和版权信息也随应用分发。

本项目由 cyanask 独立维护。LibreOffice 商标归 The Document Foundation 所有，本项目未获该基金会背书。
