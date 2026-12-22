# termux-apk-builder

> 在 Android 手机上用 **Termux** 交互式编译 Gradle 项目为 APK 的脚本，无需电脑。

[![Platform](https://img.shields.io/badge/platform-Termux%20%7C%20Android-brightgreen)](https://termux.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Version](https://img.shields.io/badge/version-v2.5.1-blue)](https://github.com/1Charizard/termux-apk-builder/blob/main/VERSION)
[![GitHub stars](https://img.shields.io/github/stars/1Charizard/termux-apk-builder?style=social)](https://github.com/1Charizard/termux-apk-builder)

## 🎯 30 秒上手

1. 打开 **Termux**（[F-Droid 版](https://f-droid.org/packages/com.termux/)，不是 Play Store 版）
2. 复制下面这一行命令执行：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh
```
如何启动？
```
bash ~/build.sh
```

3. 按提示粘贴你的 Gradle 项目路径（含 `gradlew` / `build.gradle` 的那一层），回车
4. 等编译完成，**所有产出在**手机文件管理器 → `termux-apk-builder/<项目名>/`，直接点 APK 安装

---

## 📖 简介

`build.sh` 是一个在 **Termux** 里运行的交互式构建脚本。运行后粘贴项目根目录路径，脚本会自动完成：

- 复制源码到 `/storage/emulated/0/termux-apk-builder/<项目名>/`（**共享存储**，文件管理器可见）
- 安装 JDK 17 / wget / unzip / aapt / git
- 下载并配置 Android SDK 命令行工具到 `~/termux-apk-builder/android-sdk/`（私有目录）
- 接受 SDK 许可并安装 `platform-tools`、`platforms;android-34`、`build-tools;34.0.0`
- 强制 Gradle 使用 Termux 自带的 **ARM 版 aapt2**（规避 bionic 环境下的 aapt2 崩溃）
- 限制 JVM 堆内存为 2G，避免被系统杀进程
- 在共享存储工作目录内执行 `bash ./gradlew assembleDebug --no-daemon`
- 自动定位 APK，**所有产出留在项目目录内**（不写 Download、不散落）
- 输出完整路径汇总：输入 / 副本 / 产物 / 缓存 / 本次新增文件

适合 **没有电脑**、只有一台 Android 手机，却想自己编译 APK（尤其 Xposed / LSPosed 模块）的用户。

---

## 🚀 部署方式

提供两种部署方式，任选其一。

### 方式一（推荐）

无需 clone、无需手动下载，复制下面这一行到 Termux 回车即可：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh && bash ~/build.sh
```

脚本会自动下载到 `~/build.sh` 并立即启动。运行后提示粘贴项目根目录路径，回车即可开始构建。

**后续再次使用**（脚本已存在，无需重复下载）：

```bash
bash ~/build.sh
```

**更新到最新版**：

```bash
curl -fsSL https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh -o ~/build.sh
```

> **原理**：`curl` 把脚本下载到 `~/build.sh`，`&&` 保证下载成功才执行，`bash ~/build.sh` 的 stdin 仍是终端，脚本里的 `read` 能正常等待你粘贴路径。
>
> ⚠️ 不要用 `curl ... | bash`，管道会占用 stdin，导致脚本无法读取输入。

---

### 方式二：手动下载

#### 步骤 1：获取脚本文件

**A. 网页直接下载**

打开 [仓库页面](https://github.com/1Charizard/termux-apk-builder)，点击 `build.sh` → 右上角 **Raw** 按钮 → 长按页面「全选 → 复制」→ 粘贴到 Termux 编辑器保存。

或点 **Download raw file**（下载箭头图标）→ 文件保存到手机 `Download/` 目录。

**B. 手机浏览器下载**

浏览器打开：

```
https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh
```

长按页面 → **保存页面** → 保存到 `Download/build.sh`。

**C. git clone 整个仓库**

```bash
pkg install -y git
git clone https://github.com/1Charizard/termux-apk-builder.git
cp termux-apk-builder/build.sh ~/build.sh
chmod +x ~/build.sh
```

#### 步骤 2：把文件放到 Termux 可访问的位置

```bash
# 首次授予存储权限
termux-setup-storage
# 弹窗点【允许】

# 如果通过浏览器下载到 Download/，复制到 Termux 家目录
cp /sdcard/Download/build.sh ~/build.sh

# 赋予执行权限
chmod +x ~/build.sh
```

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

| | 方式一 | 方式二：手动 |
|---|---|---|
| 命令长度 | 一行（90 字符） | 3~5 行 |
| 适合人群 | 快速上手、不想折腾 | 想读源码、离线使用、想改脚本 |
| 需要网络 | 首次需要 | 下载后不需要 |
| 更新 | 重新执行一行命令 | 重新下载或 `git pull` |
| 拿到 README/LICENSE | ❌ 只有脚本 | ✅ `git clone` 时全部拿到 |
| 上手难度 | ⭐ | ⭐⭐ |

---

### 卸载

清理所有脚本产生的文件：

```bash
rm -f ~/build.sh
rm -rf ~/termux-apk-builder                          # 工具链（SDK + Gradle 缓存）
rm -rf /storage/emulated/0/termux-apk-builder        # 所有编译产出
```

`~/storage` 是 Termux 系统软链接，**不要删除**（影响其他 Termux 功能）。如需清理：

```bash
rm -rf ~/storage          # 下次 termux-setup-storage 会重建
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
| 🗂️ 目录分离 | 工具链（SDK/Gradle 缓存）在私有目录，**所有产出在共享存储** |
| 🧽 每次清脏缓存 | 每次构建前清理构建缓存，避免上次失败影响下次 |
| 🧹 旧版遗留自愈 | 自动清理私有目录内旧版本遗留的项目副本 |
| 🔄 更新检测 | 启动时非侵入式提示新版本，可忽略继续使用 |
| 🚨 失败诊断 | 构建失败给出 6 条排查清单 + 可选清理依赖缓存 |
| 📋 完整日志 | 全程输出同时写入 `~/termux-apk-builder/apk_build_last.log` |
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
============================================
  APK 交互式构建脚本   v2.5.1
  构建时间: 2026-xx-xx xx:xx:xx
  工具链目录: /data/data/com.termux/files/home/termux-apk-builder
  产出目录:   /data/data/com.termux/files/home/storage/shared/termux-apk-builder
============================================

请粘贴项目根目录路径（含 gradlew / build.gradle 的那一层），回车：
```

粘贴路径（例如 `/sdcard/源码/WechatXposedHook-main`）后回车，脚本自动执行 7 个步骤：

```
[1/7] 复制源码到共享存储工作目录
[2/7] 检查基础依赖
[3/7] 配置 Android SDK
[4/7] 接受 SDK 许可
[5/7] 安装 SDK 组件
[6/7] 配置 AAPT2 override
[7/7] 编译 APK（工作目录在共享存储）
```

### 输出位置

**所有编译产出（源码副本 + 构建中间文件 + APK）都在共享存储**，手机文件管理器直接可见：

| 位置 | 路径 | 说明 |
|---|---|---|
| APK 副本 | `/storage/emulated/0/termux-apk-builder/<项目名>/<项目>-debug.apk` | 项目根目录，方便查找 |
| APK 原始产物 | `/storage/emulated/0/termux-apk-builder/<项目名>/app/build/outputs/apk/debug/` | Gradle 默认输出 |
| 完整构建中间产物 | `/storage/emulated/0/termux-apk-builder/<项目名>/app/build/` | 报告、临时产物等 |
| 源码副本 | `/storage/emulated/0/termux-apk-builder/<项目名>/` | 从源目录复制过来的项目 |

**工具链不在产出目录**（SDK、Gradle 缓存需要执行权限和快速 IO）：

| 项 | 位置 |
|---|---|
| Android SDK | `~/termux-apk-builder/android-sdk/` |
| Gradle 用户目录 | `~/termux-apk-builder/.gradle/` |
| 构建日志 | `~/termux-apk-builder/apk_build_last.log` |

### 如何安装 APK

APK 已在共享存储，**手机文件管理器直接点击即可安装**：

1. 打开文件管理器 → `termux-apk-builder/`
2. 进入对应项目文件夹
3. 点击 `<项目>-debug.apk`
4. 允许"安装未知来源应用"（首次）

或 adb：

```bash
adb install /storage/emulated/0/termux-apk-builder/<项目名>/<项目>-debug.apk
```

### 构建报告

脚本结束前会打印：

1. **文件位置总清单**（目录 / 工具 / 产物 / 中间文件 / 缓存）
2. **本次构建新增文件**（通过时间戳精确识别，分类列出）
3. **大总结**（一句话概括输入、工具、产物、位置、耗时、大小）

完整输出同时保存到 `~/termux-apk-builder/apk_build_last.log`。

---

## 🗂️ 目录结构

### 共享存储（`/storage/emulated/0/`，手机文件管理器可见）

```
/storage/emulated/0/termux-apk-builder/
├── <项目A>/                         ← 当前 / 历史项目
│   ├── gradlew
│   ├── build.gradle
│   ├── settings.gradle
│   ├── gradle.properties
│   ├── app/
│   │   ├── build.gradle
│   │   └── build/                   ← 完整构建中间产物
│   │       ├── outputs/apk/debug/
│   │       │   └── <项目A>-debug.apk   ← APK 原始产物
│   │       └── reports/
│   └── <项目A>-debug.apk            ← APK 副本（项目根）
└── <项目B>/                         ← 其他历史项目保留
```

### Termux 私有目录（工具链，不对外显示）

```
~/                                          ← Termux 家目录
├── build.sh                                ← 主脚本（从这里运行）
└── termux-apk-builder/                     ← 工具链目录
    ├── android-sdk/                        ← Android SDK（需执行权限）
    │   ├── cmdline-tools/latest/
    │   ├── platform-tools/
    │   ├── platforms/android-34/
    │   └── build-tools/34.0.0/
    ├── .gradle/                            ← Gradle 用户目录（快速 IO）
    │   ├── caches/
    │   │   ├── modules-2/                  ← 下载的依赖（保留）
    │   │   ├── build-cache-1/              ← 构建产物缓存（每次清）
    │   │   ├── transforms-3/               ← 依赖转换缓存（每次清）
    │   │   └── journal-1/                  ← 索引日志（每次清）
    │   ├── wrapper/                        ← Gradle 发行版本体
    │   ├── daemon/
    │   └── gradle.properties               ← aapt2 override 配置
    ├── ct_tmp/                             ← SDK 解压临时目录（每次清）
    ├── .build_banner                       ← banner 缓存
    ├── .build_marker                       ← 构建时间戳标记
    └── apk_build_last.log                  ← 最近一次构建完整日志
```

### 为什么分开

| 项 | 共享存储 | 私有目录 |
|---|---|---|
| 可执行文件（SDK、gradle） | ❌ noexec 挂载 | ✅ 可执行 |
| Gradle 依赖缓存（几十万小文件） | ❌ IO 极慢 | ✅ 快 |
| 工作副本 + 构建产物 + APK | ✅ 可读写，文件管理器可见 | ✅（但不方便） |

**结论**：产出走共享、工具链走私有——各取所长。

### 每次构建前清理范围

| 清理 | 保留 |
|---|---|
| `/storage/emulated/0/termux-apk-builder/<当前项目>/`（清空后重新 cp） | `/storage/emulated/0/termux-apk-builder/<历史项目>/` |
| `~/termux-apk-builder/ct_tmp/` | `~/termux-apk-builder/android-sdk/` |
| `~/termux-apk-builder/.build_marker` | `~/termux-apk-builder/.gradle/wrapper/` |
| `.gradle/caches/{build-cache-1,transforms-3,journal-1}` | `.gradle/caches/modules-2/` |
| | `.gradle/gradle.properties` |
| | 日志、banner |
| 私有目录旧版遗留的项目副本（自愈扫描） | |

---

## ❓ 常见问题

### 1. 编译好的 APK 在手机哪里找？

**手机文件管理器 → `termux-apk-builder/` → 进入对应项目文件夹 → 点击 `<项目>-debug.apk`** 即可安装。

或者用 adb：

```bash
adb install /storage/emulated/0/termux-apk-builder/<项目名>/<项目>-debug.apk
```

APK 不在 `Download/`，也不在 Termux 私有目录——**所有编译产出都在 `/storage/emulated/0/termux-apk-builder/<项目名>/` 里**。

### 2. 为什么 SDK 和 Gradle 缓存不在共享存储？

- **可执行文件**（`aapt2`、`sdkmanager`、`gradle` 等）：共享存储挂载时带 `noexec`，无法执行
- **Gradle 依赖缓存**（几十万小文件）：共享存储 IO 极慢，会严重拖慢编译

所以工具链放 Termux 私有目录，产出放共享存储——各取所长。

### 3. 第一次运行报存储权限错误

手动运行一次：

```bash
termux-setup-storage
```

在系统弹窗点 **允许**，然后**完全关闭 Termux 再重新打开**。

### 4. 报 `SDK 组件安装失败` 或 `platforms;android-XX not found`

项目 `build.gradle` 里的 `compileSdk` 与脚本默认的 `android-34` 不一致。手动补装：

```bash
export ANDROID_HOME=$HOME/termux-apk-builder/android-sdk
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH
sdkmanager "platforms;android-33"
```

版本号按项目 `compileSdk` 改。

### 5. 报 `Unsupported class file major version` 或 `Minimum supported Gradle`

项目的 AGP / Gradle 版本与 JDK 17 不兼容。二选一：

- 升级项目 `build.gradle` 里的 AGP 到 7.0+
- 或改脚本用 JDK 11：`pkg install openjdk-11`

### 6. 报 `Could not resolve ...`（依赖 404）

项目 `build.gradle` 的 `repositories` 里可能引用了已下线的仓库（如 JCenter）。改用 `mavenCentral()` 或 `google()`。

### 7. 编译时被系统杀进程 / `OutOfMemoryError`

调低 JVM 堆内存。编辑项目 `gradle.properties`：

```
org.gradle.jvmargs=-Xmx1g
```

或关闭后台应用、清内存后重跑。

### 8. 共享存储编译慢 / 报 IO 权限错误

共享存储 IO 比私有目录慢，编译时间会比纯私有目录长一些（通常 1~2 倍）。如果遇到权限/IO 问题：

1. 确认 `termux-setup-storage` 已授权
2. 确认 `/storage/emulated/0/termux-apk-builder/` 可写（文件管理器里能创建文件）
3. 确认手机有足够剩余空间（≥ 2GB）

### 9. 构建失败提示清理依赖缓存，选 y 还是 N？

脚本会在构建失败时询问是否清理 `modules-2`（下载的依赖缓存，几百 MB）：

- **选 y**：彻底清理依赖，下次运行会重新下载。适合怀疑依赖损坏的情况，但会耗流量和时间
- **选 N / 直接回车**：保留依赖，只清理构建缓存（每次自动清），通常足够

建议先按 N 试一次，还失败再选 y。

### 10. 项目包含 NDK / C++ 原生代码

**手机端基本不可行**。NDK 交叉编译对 CPU 架构、工具链、内存要求都很高，脚本不保证成功。

### 11. 脚本对 AOSP 源码片段无效

脚本假设项目是标准 Gradle 项目（有 `gradlew` 或 `build.gradle`）。AOSP 构建系统（`Android.mk` / `Android.bp` / `mm` / `soong`）无法用本脚本处理。

### 12. root 用户可以跑吗？

可以，但**不建议**。root 环境下 `PATH`、`JAVA_HOME`、`ANDROID_HOME` 经常缺失，反而报错更多。用普通 Termux 用户即可。

### 13. `curl` 命令报 `command not found`

Termux 默认带 curl。如果确实没有：

```bash
pkg install -y curl
```

### 14. 编译出的 Xposed 模块装上不生效？

脚本只负责**编译 APK**。Xposed / LSPosed 模块还需要：

- 手机已 root 并装有 **LSPosed**（或 EdXposed）框架
- 在框架里勾选该模块并指定作用域（如微信）
- 重启目标应用（或手机）

### 15. 上次构建失败，下次能自动恢复吗？

**能**。脚本每次构建前会清理：

- 当前项目目录（重新从源目录复制）
- Gradle 构建缓存（`build-cache-1`、`transforms-3`、`journal-1`）

所以每次都是干净状态，失败不会污染下次。

### 16. 历史项目占空间怎么清？

`/storage/emulated/0/termux-apk-builder/<项目名>/` 里每次编译后会保留，方便对比。不想留可以手动删：

```bash
# 删除某个项目
rm -rf /storage/emulated/0/termux-apk-builder/<项目名>

# 删除所有历史项目
rm -rf /storage/emulated/0/termux-apk-builder/*
```

或者用文件管理器打开 `termux-apk-builder/`，长按文件夹删除。

### 17. 私有目录里出现两份源码，是重复的吗？

**不是重复，是旧版本遗留**。v2.5.0 之前，工作副本放在私有目录 `~/termux-apk-builder/<项目名>/` 或 `~/termux-apk-builder/项目/<项目名>/`。v2.5.0 起改用共享存储。

v2.5.1 开始，脚本每次运行时会**自动扫描并清理**私有目录内的旧版项目副本（识别标准：目录里有 `gradlew` 或 `build.gradle`），只保留 `android-sdk/`、`.gradle/`、`ct_tmp/` 等工具链目录。

如果想手动清：

```bash
# 删旧版遗留的 "项目/" 目录
rm -rf ~/termux-apk-builder/项目

# 删旧版遗留的项目副本
for d in ~/termux-apk-builder/*/; do
  case "$(basename "$d")" in android-sdk|.gradle|ct_tmp) continue ;; esac
  [ -f "$d/gradlew" ] || [ -f "$d/build.gradle" ] && rm -rf "$d"
done
```

### 18. 更新提示不出现 / 一直出现

发布新版本时**必须同时改两处**：

- 仓库 `VERSION` 文件（给用户看"有新版本"）
- `build.sh` 里的 `SCRIPT_VERSION`（脚本自身版本）

只改一处会导致提示异常。两处一致时，最新版用户不会看到提示，旧版用户会看到。

### 19. `~/storage` 能移到别处吗？

**不能**。`~/storage` 是 `termux-setup-storage` 创建的软链接集合（指向 `/storage/emulated/0`），移动会让所有路径失效。它不属于脚本产生的"杂乱文件"，是 Termux 系统的必要占位。

---

## ⚠️ 已知限制

- 仅支持 **Termux（bionic）** 原生环境；Proot / Debian 不适用（脚本硬编码 Termux 路径）
- 默认 SDK 版本为 `android-34`，其他版本需手动补装
- 只构建 `assembleDebug`，Release 需自行签名
- 含 NDK 原生代码的项目失败率较高
- 非标准 Gradle 项目（Maven / Ant / 手工 javac）不支持
- `~/storage` 不可移动
- 共享存储挂载带 `noexec`，编译用 `bash ./gradlew` 而不是 `./gradlew`

---

## 🔄 版本历史

| 版本 | 主要变化 |
|---|---|
| v2.5.1 | 精简废弃代码（合并 `AAPT_BIN`/`AAPT2_PATH`、删重复 export、删无意义的 `chmod +x`）；加旧版私有目录工作副本自愈清理 |
| v2.5.0 | **工作副本 + 构建产物 + APK 移到共享存储** `/storage/emulated/0/termux-apk-builder/`，工具链保留私有；不再写 Download |
| v2.4.0 | 去掉 Download 复制逻辑（只保留项目目录内 APK 副本） |
| v2.3.0 | 工作副本移到 `~/termux-apk-builder/<项目名>/`，历史项目保留，APK 副本放项目目录内 |
| v2.2.x | 数据集中到 `~/termux-apk-builder/`，`GRADLE_USER_HOME` 重定向 |
| v2.0.0 | 引入自动更新检测、每次清脏缓存、失败询问清理依赖 |
| v1.x | 初始版本：交互式构建 + 完整路径报告 |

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