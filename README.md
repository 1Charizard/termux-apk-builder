# termux-apk-builder

> 在 Android 手机上用 **Termux** 交互式编译 Gradle 项目为 APK 的脚本，无需电脑。

[![Platform](https://img.shields.io/badge/platform-Termux%20%7C%20Android-brightgreen)](https://termux.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![GitHub stars](https://img.shields.io/github/stars/1Charizard/termux-apk-builder?style=social)](https://github.com/1Charizard/termux-apk-builder)

## 🎯 30 秒上手

1. 打开 **Termux**（[F-Droid 版](https://f-droid.org/packages/com.termux/)，不是 Play Store 版）
2. 复制下面这一行命令执行：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh && bash ~/build.sh
```

3. 按提示粘贴你的 Gradle 项目路径（含 `gradlew` / `build.gradle` 的那一层），回车
4. 等编译完成，APK 会出现在手机的 `Download` 文件夹

---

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

适合 **没有电脑**、只有一台 Android 手机，却想自己编译 APK（尤其 Xposed / LSPosed 模块）的用户。

---

## 🚀 部署方式

提供两种部署方式，任选其一。

### 方式一：一键云端部署（推荐，最省事）

无需 clone、无需手动下载，复制下面这一行到 Termux 回车即可：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh && bash ~/build.sh
```

脚本会自动下载到 `~/build.sh` 并立即启动。运行后提示粘贴项目根目录路径，回车即可开始构建。

**后续再次使用**（脚本已存在，无需重复下载）：

```bash
bash ~/build.sh
```

**更新到最新版**（重新拉取并运行）：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh && bash ~/build.sh
```

> **原理**：`curl` 把脚本下载到 `~/build.sh`，`&&` 保证下载成功才执行，`bash ~/build.sh` 的 stdin 仍是终端，脚本里的 `read` 能正常等待你粘贴路径。
>
> ⚠️ 不要用 `curl ... | bash`，管道会占用 stdin，导致脚本无法读取输入。

---

### 方式二：手动下载部署（适合想读源码 / 离线使用 / 想改脚本的用户）

#### 步骤 1：获取脚本文件

三种途径任选其一：

**A. 网页直接下载**

打开 [仓库页面](https://github.com/1Charizard/termux-apk-builder)，点击 `build.sh` 文件 → 右上角 **Raw** 按钮 → 长按页面「全选 → 复制」→ 粘贴到 Termux 编辑器保存（见步骤 2）。

或者点 **Download raw file**（下载箭头图标）→ 文件保存到手机 `Download/` 目录。

**B. 手机浏览器下载**

直接在浏览器打开：

```
https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh
```

长按页面 → **保存页面** → 选择保存到 `Download/build.sh`。

**C. git clone 整个仓库**（推荐给熟悉 git 的用户）

```bash
pkg install -y git
git clone https://github.com/1Charizard/termux-apk-builder.git
cd termux-apk-builder
chmod +x build.sh
```

#### 步骤 2：把文件放到 Termux 可访问的位置

如果通过浏览器 / 网页下载到了手机 `Download/` 目录，需要复制到 Termux 内部（因为 Termux 对共享存储执行有限制）：

```bash
# 先授予存储权限（仅首次）
termux-setup-storage
# 弹窗点【允许】

# 复制到 Termux 家目录
cp /sdcard/Download/build.sh ~/build.sh

# 赋予执行权限
chmod +x ~/build.sh
```

如果是 `git clone` 方式，直接进入仓库目录即可，跳过这步。

#### 步骤 3：运行

```bash
bash ~/build.sh
```

或（如果已 `chmod +x`）：

```bash
~/build.sh
```

粘贴项目根目录路径，回车开始构建。

---

### 两种方式对比

| | 方式一：一键云端 | 方式二：手动部署 |
|---|---|---|
| 命令长度 | 一行（90 字符） | 3~5 行 |
| 适合人群 | 快速上手、不想折腾 | 想读源码、离线使用、想改脚本 |
| 需要网络 | 首次需要 | 下载后不需要 |
| 更新 | 重新执行一行命令 | 重新下载或 `git pull` |
| 拿到 README/LICENSE | ❌ 只有脚本 | ✅ `git clone` 时全部拿到 |
| 上手难度 | ⭐ | ⭐⭐ |

---

### 卸载

如需清理：

```bash
rm -f ~/build.sh
rm -f ~/apk_build_last.log
rm -rf ~/build_work          # 工作副本
rm -rf ~/android-sdk         # Android SDK（可选，占空间较大）
rm -rf ~/.gradle             # Gradle 缓存（可选）
```

或 `git clone` 方式直接删仓库目录：

```bash
rm -rf ~/termux-apk-builder
```

---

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

---

## ⚙️ 依赖

- **Termux**（必须从 [F-Droid](https://f-droid.org/packages/com.termux/) 安装，Play Store 版已停更）
- 手机存储权限（脚本会自动请求）
- 建议 ≥ 4GB 可用空间
- 能访问 `dl.google.com` 与 Maven 仓库的网络

---

## 📲 使用

```bash
bash ~/build.sh
```

运行后终端提示：

```
==========================================
  APK 交互式构建脚本
  构建时间: 2026-xx-xx xx:xx:xx
==========================================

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

---

## 🗂️ 目录结构

构建过程涉及的所有路径：

```
~/                                    # Termux 家目录
├── build.sh                          # 本脚本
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

---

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

### 9. `curl` 命令报 `command not found`

Termux 默认带 curl。如果确实没有：

```bash
pkg install -y curl
```

### 10. 编译出的 Xposed 模块装上不生效？

脚本只负责**编译 APK**。Xposed / LSPosed 模块还需要：

- 手机已 root 并装有 **LSPosed**（或 EdXposed）框架
- 在框架里勾选该模块并指定作用域（如微信）
- 重启目标应用（或手机）

没有这些，APK 能装但不会工作。

---

## ⚠️ 已知限制

- 仅支持 **Termux（bionic）** 原生环境；Proot / Debian 不适用（脚本硬编码 Termux 路径）
- 默认 SDK 版本为 `android-34`，其他版本需手动补装
- 只构建 `assembleDebug`，Release 需自行签名
- 含 NDK 原生代码的项目失败率较高
- 非标准 Gradle 项目（Maven / Ant / 手工 javac）不支持

---

## 🤝 贡献

欢迎提交 Issue 和 PR：

1. Fork 本仓库
2. 新建分支 `git checkout -b feature/xxx`
3. 提交改动 `git commit -am 'Add xxx'`
4. 推送 `git push origin feature/xxx`
5. 打开 Pull Request

---

## 📄 许可

本项目采用 [MIT License](LICENSE) 开源。

---

## 🙏 致谢

- [Termux](https://termux.dev) — 让 Android 拥有 Linux 终端的强大工具
- [Android SDK Command-Line Tools](https://developer.android.com/studio#command-tools) — 官方命令行构建工具
- 所有在无电脑环境下折腾 APK 构建的开发者

---

## ⭐ Star History

如果这个脚本帮到你，点个 Star 支持一下 ⭐

[![Star History Chart](https://api.star-history.com/svg?repos=1Charizard/termux-apk-builder&type=Date)](https://star-history.com/#1Charizard/termux-apk-builder&Date)