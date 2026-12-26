# 从源码组装 macOS 发行包

本项目以 LibreOffice 26.8.0.3 的 Apple 芯片正式版为基础，重新编译了负责资源读取的 SAL 组件，并编译了最近文档列表组件。其余程序取自对应的官方镜像。上游源码、构建依赖和版权文件见 [SOURCES.md](SOURCES.md) 与 [NOTICE.md](NOTICE.md)。

## 构建环境

本次使用 Apple 芯片 Mac、Xcode 的 Apple Clang 21、GNU Make 4.4.1、GNU m4 1.4.20、gperf 3.3、Meson、Ninja、Python 3.13、pkg-config 和 GNU gettext。需要命令行开发工具及 macOS SDK。Meson 要能由构建用的 Python 导入。GNU 工具应排在系统旧版工具前。如果 GNU Make 的命令名是 make，可将 GNUMAKE 设为它的绝对路径。

在仓库根目录执行下列命令。源码、输入和工作目录的路径请避开空格，最终应用支持空格及中文路径。使用全新输出目录。脚本不会安装依赖，也不会改写“应用程序”里的现用版本。

## 取得固定版本的输入

~~~bash
set -e
mkdir -p inputs/tarballs
base=https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3
(
  cd inputs
  curl -fLSs "$base/src/libreoffice-26.8.0.3.tar.xz" -O
  shasum -a 256 -c ../upstream/core.sha256
  while read -r hash file; do
    curl -fLSs "$base/mac/aarch64/$file" -O
  done < ../upstream/images.sha256
  shasum -a 256 -c ../upstream/images.sha256
  cd tarballs
  while read -r hash file; do
    curl -fLSs "https://dev-www.libreoffice.org/src/$file" -O
  done < ../../upstream/build-deps.sha256
  shasum -a 256 -c ../../upstream/build-deps.sha256
)
~~~

## 编译和打包

~~~bash
mkdir -p out/stock out/zh
bash packaging/build-sal.sh inputs out/build
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$PWD/out/stock" inputs/*aarch64.dmg
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$PWD/out/zh" inputs/*zh-CN.dmg
bash packaging/build-recent.sh out/build/libreoffice-26.8.0.3 out/stock/LibreOffice.app out/build/libNeroRecent.dylib
bash packaging/assemble.sh out/stock out/zh out/build/libuno_sal.dylib.3 out/image
hdiutil detach "$PWD/out/zh"
hdiutil detach "$PWD/out/stock"
bash packaging/make-dmg.sh out/image out/LO-Nero-macOS-arm64-unnotarized.dmg
~~~

如果组装中途失败，请先用访达推出仍挂载的官方镜像。组装脚本检查原厂应用签名、版本、中文语言包哈希、SAL 架构和导出符号。它从官方镜像和仓库文件重建界面，不读取个人设置。主题 SVG 以相对路径更新进对应图标库。菜单、工具栏和界面默认值来自 overlay，简体中文的 Sfx 翻译由 gettext 编译。

本次发布采用已在日常应用中实测的 SAL。其 SHA-256 为 `9742af77650d701be1c5fba185f6194e699c456b3db4264b5d1c187ec54f141b`。编译路径、工具链、Mach-O 标识及签名会影响二进制哈希，重新构建不承诺逐字节相同。核对改动时，脚本会将应用补丁后的两个源码文件与 src/sal 中的文件逐字节比较。

最近文档组件使用相同版本的 LibreOffice 头文件和原厂程序库编译。组装脚本从 SAL 所在目录取用 libNeroRecent.dylib，仅为启动中心登记新的构造函数。该组件调用原有启动中心，沿用浏览、打开、置顶、移除、筛选和模板功能。更换上游版本时请重新核对接口和布局，再构建该组件。

## 复核

- 运行 `codesign --verify --deep --strict "out/image/L.O.- Nero.app"` 校验文件完整性。这里使用本地签名，不提供开发者身份和 Apple 公证。
- 从生成的磁盘映像把应用复制到独立目录，推出磁盘映像，再打开这份拷贝。首次启动应显示中文首页，表格应有精简页签，文本文档应有单行工具栏。不要用现用个人设置代替首次启动测试。
- 从访达或程序坞启动时，应用进程会设置 `PYTHONDONTWRITEBYTECODE=1`。直接运行包内的 soffice 做命令行转换时，也请为该次命令加上这个环境变量，避免内置 Python 把缓存写进已签名的应用包。
- 修改本项目时请保持非官方版本标识，保留对应源码、许可证和第三方声明。
