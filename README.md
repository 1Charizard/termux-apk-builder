# termux-apk-builder

> 在 Android 手机上用 **Termux** 交互式编译 Gradle 项目为 APK 的脚本，无需电脑。

[![Platform](https://img.shields.io/badge/platform-Termux%20%7C%20Android-brightgreen)](https://termux.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)

## 📖 简介

`build.sh` 是一个在 **Termux** 里运行的交互式构建脚本。运行后粘贴项目根目录路径，脚本会自动完成：

- 复制源码到 Termux 内部目录（规避共享存储权限问题）
- 安装 JDK 17 / wget / unzip / aapt / git
- 下载并配置 Android SDK 命令行工具
- 接受 SDK 许可并安装 `platform-tools`、`platforms;android-34`、`build-tools;34.0.0`
- 强制 Gradle 使用 Termux 自带的 **ARM 版 aapt2**（规避 bionic 环境下的 aapt2 崩溃）
- 限制 JVM 堆内存为 2G，避免被系统杀进程
- 执行 `./gradlew assembleDebug --no-daemon`
- 自动定位生成的 APK，复制到手机 `Download/` 和 Termux `~/`
- 输出完整路径汇总：输入 / 副本 / 产物 / 缓存 / 本次新增文件

适合 **没有电脑**、只有一台 Android 手机，却想自己编译 APK（尤其 Xposed/LSPosed 模块）的用户。

## ✨ 特性

| 特性 | 说明 |
|---|---|
| 🖐️ 交互式 | 运行后粘贴项目路径，无需记命令 |
| 📦 全自动环境 | 首次自动下载 SDK + 组件，二次运行自动跳过 |
| 🧹 自动清理输入 | 自动去除粘贴路径的首尾空格、引号、尾部 `/` |
| 🛡️ 权限处理 | 首次自动触发 `termux-setup-storage` 弹窗 |
| 🧩 aapt2 override | 自动写入 `android.aapt2FromMavenOverride`，解决 ARM 架构兼容 |
| 💾 内存保护 | 自动写入 `org.gradle.jvmargs=-Xmx2g` |
| 📋 完整日志 | 全程输出同时写入 `~/apk_build_last.log` |
| 🔍 路径追踪 | 构建结束输出：输入 → 副本 → 产物 → 缓存 → 新增文件 |
| ❗ 明确报错 | 关键步骤失败时给出具体原因和修复建议 |

## ⚙️ 依赖

- **Termux**（必须从 [F-Droid](https://f-droid.org/packages/com.termux/) 安装，Play Store 版已停更）
- 手机存储权限（脚本会自动请求）
- 建议 ≥ 4GB 可用空间
- 能访问 `dl.google.com` 与 Maven 仓库的网络

## 🚀 安装

```bash
# 1. 克隆仓库
git clone https://github.com/你的用户名/termux-apk-builder.git
cd termux-apk-builder

# 2. 赋予执行权限
chmod +x build.sh

# 3. 运行
bash build.sh
```

也可以直接下载单文件使用：

```bash
curl -L -o build.sh https://raw.githubusercontent.com/你的用户名/termux-apk-builder/main/build.sh
chmod +x build.sh
```

## 📲 使用

```bash
bash build.sh
```

运行后终端提示：

```
请粘贴项目根目录路径（含 gradlew / build.gradle 的那一层），回车：
```

粘贴路径（例如 `/sdcard/源码/WechatXposedHook-main`）后回车，脚本自动执行 7 个步骤：

```
[1/7] 复制源码到 Termux 内部目录
[2/7] 检查基础依赖
[3/7] 配置 Android SDK
[4/7] 接受 SDK 许可
[5/7] 安装 SDK 组件
[6/7] 配置 AAPT2 override
[7/7] 编译 APK
```

### 输出位置

编译成功后 APK 会在三个地方各留一份：

| 位置 | 路径 | 用途 |
|---|---|---|
| 手机文件管理器 | `/sdcard/Download/xxx.apk` | 直接点击安装 |
| Termux 家目录 | `~/xxx.apk` | 命令行操作 |
| 项目构建目录 | `~/build_work/<项目名>/app/build/outputs/apk/debug/` | 原始产物 |

### 构建报告

脚本结束前会打印：

1. **文件位置总清单**（输入 / 工具 / 产物 / 中间文件 / 缓存）
2. **本次构建新增文件**（通过时间戳精确识别，分类列出）
3. **大总结**（一句话概括输入、工具、产物、位置、耗时、大小）

完整输出同时保存到 `~/apk_build_last.log`。

## 🗂️ 目录结构

构建过程涉及的所有路径：

```
~/                                    # Termux 家目录
├── build.sh                        # 本脚本
├── apk_build_last.log                # 最近一次构建完整日志
├── build_work/                       # 工作副本（按项目名分目录）
│   └── <项目名>/
│       ├── app/build/outputs/apk/    # APK 原始产物
│       └── ...
├── android-sdk/                      # Android SDK
│   ├── cmdline-tools/latest/
│   ├── platform-tools/
│   ├── platforms/android-34/
│   └── build-tools/34.0.0/
├── .gradle/                          # Gradle 缓存
│   ├── caches/
│   ├── wrapper/
│   ├── daemon/
│   └── gradle.properties             # 全局配置（aapt2 override）
└── storage/downloads/                # 手机 Download 目录（软链接）
```

## ❓ 常见问题

### 1. 第一次运行报存储权限错误

手动运行一次：

```bash
termux-setup-storage
```

在系统弹窗点 **允许**，然后**完全关闭 Termux 再重新打开**。

### 2. 报 `SDK 组件安装失败` 或 `platforms;android-XX not found`

项目 `build.gradle` 里的 `compileSdk` 与脚本默认的 `android-34` 不一致。手动补装：

```bash
export ANDROID_HOME=$HOME/android-sdk
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH
sdkmanager "platforms;android-33"
```

版本号按项目 `compileSdk` 改。

### 3. 报 `Unsupported class file major version` 或 `Minimum supported Gradle`

项目的 AGP / Gradle 版本与 JDK 17 不兼容。二选一：

- 升级项目 `build.gradle` 里的 AGP 到 7.0+
- 或改脚本用 JDK 11：`pkg install openjdk-11`

### 4. 报 `Could not resolve ...`（依赖 404）

项目 `build.gradle` 的 `repositories` 里可能引用了已下线的仓库（如 JCenter）。检查并改用 `mavenCentral()` 或 `google()`。

### 5. 编译时被系统杀进程 / `OutOfMemoryError`

调低 JVM 堆内存。编辑项目 `gradle.properties`：

```
org.gradle.jvmargs=-Xmx1g
```

或关闭后台应用、清内存后重跑。

### 6. 项目包含 NDK / C++ 原生代码

**手机端基本不可行**。NDK 交叉编译对 CPU 架构、工具链、内存要求都很高，脚本不保证成功。

### 7. 脚本对 AOSP 源码片段无效

脚本假设项目是标准 Gradle 项目（有 `gradlew` 或 `build.gradle`）。AOSP 构建系统（`Android.mk` / `Android.bp` / `mm` / `soong`）无法用本脚本处理。

### 8. root 用户可以跑吗？

可以，但**不建议**。root 环境下 `PATH`、`JAVA_HOME`、`ANDROID_HOME` 经常缺失，反而报错更多。用普通 Termux 用户即可。root 的真正用途是把 APK 装成系统应用或打 Magisk 模块，与本脚本无关。

## ⚠️ 已知限制

- 仅支持 **Termux（bionic）** 原生环境；Proot/Debian 不适用（脚本硬编码 Termux 路径）
- 默认 SDK 版本为 `android-34`，其他版本需手动补装
- 只构建 `assembleDebug`，Release 需自行签名
- 含 NDK 原生代码的项目失败率较高
- 非标准 Gradle 项目（Maven / Ant / 手工 javac）不支持

## 🤝 贡献

欢迎提交 Issue 和 PR：

1. Fork 本仓库
2. 新建分支 `git checkout -b feature/xxx`
3. 提交改动 `git commit -am 'Add xxx'`
4. 推送 `git push origin feature/xxx`
5. 打开 Pull Request

## 📄 许可

本项目采用 [MIT License](LICENSE) 开源。

## 🙏 致谢

- [Termux](https://termux.dev) — 让 Android 拥有 Linux 终端的强大工具
- [Android SDK Command-Line Tools](https://developer.android.com/studio#command-tools) — 官方命令行构建工具
- 所有在无电脑环境下折腾 APK 构建的开发者

## ⭐ Star History

如果这个脚本帮到你，点个 Star 支持一下 ⭐