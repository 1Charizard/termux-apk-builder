#!/data/data/com.termux/files/usr/bin/bash

#---------
ROOT_DIR="$HOME/termux-apk-builder"
SHARED_ROOT="$HOME/storage/shared/termux-apk-builder"
LOG_FILE="$ROOT_DIR/apk_build_last.log"
BANNER_FILE="$ROOT_DIR/.build_banner"
MARKER_FILE="$ROOT_DIR/.build_marker"
CT_TMP="$ROOT_DIR/ct_tmp"
ANDROID_HOME="$ROOT_DIR/android-sdk"
GRADLE_HOME_DIR="$ROOT_DIR/.gradle"
export ANDROID_HOME
export GRADLE_USER_HOME="$GRADLE_HOME_DIR"

SCRIPT_VERSION="2.3.1"
UPDATE_RAW_URL="https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/build.sh"
UPDATE_VERSION_URL="https://raw.githubusercontent.com/1Charizard/termux-apk-builder/main/VERSION"
#---------

#---------
if [ -z "$PREFIX" ] || [ ! -d "$PREFIX" ]; then
  echo ""
  echo "❗ 错误: 当前不是 Termux 环境"
  echo "   建议: 请在 F-Droid 版 Termux 中运行此脚本"
  echo ""
  exit 1
fi

if [ "$(id -u)" = "0" ]; then
  echo "⚠️  检测到 root 用户，建议用普通 Termux 用户运行（root 环境 PATH 不完整）。"
fi

if [ ! -d "$HOME/storage" ]; then
  echo "→ 首次运行，正在请求存储权限，请在弹窗点【允许】..."
  termux-setup-storage 2>/dev/null || true
  sleep 2
fi
if [ ! -r "$HOME/storage" ]; then
  echo ""
  echo "❗ 错误: 无法访问共享存储"
  echo "   建议: 手动运行 termux-setup-storage 并在弹窗点允许"
  echo ""
  exit 1
fi

mkdir -p "$ROOT_DIR" "$SHARED_ROOT" "$GRADLE_HOME_DIR"
#---------

#---------
check_update() {
  command -v curl >/dev/null 2>&1 || return 0
  local remote_ver
  remote_ver=$(curl -fsSL --connect-timeout 5 --max-time 10 "$UPDATE_VERSION_URL" 2>/dev/null | head -1 | tr -d '[:space:]')
  [ -z "$remote_ver" ] && return 0
  [ "$remote_ver" = "$SCRIPT_VERSION" ] && return 0
  local newer
  newer=$(printf '%s\n%s\n' "$SCRIPT_VERSION" "$remote_ver" | sort -V | tail -1)
  if [ "$newer" = "$remote_ver" ]; then
    echo "[提示] 新版本 v$remote_ver 可用（当前 v$SCRIPT_VERSION），忽略即可不影响正常使用"
    echo "       更新命令如下"
    echo ""
    echo "     curl -fsSL $UPDATE_RAW_URL -o ~/build.sh    "
  fi
}
#---------

#---------
clean() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  s="${s%\"}"; s="${s#\"}"
  s="${s%\'}"; s="${s#\'}"
  s="${s%/}"
  printf '%s' "$s"
}
#---------

#---------
list_newer() {
  local dir="$1"; local marker="$2"; local label="$3"; local max="${4:-15}"
  if [ ! -e "$marker" ]; then echo "  $label: （缺少时间标记）"; return; fi
  if [ ! -d "$dir" ]; then echo "  $label: （目录不存在）"; return; fi
  local count
  count=$(find "$dir" -type f -newer "$marker" 2>/dev/null | wc -l | tr -d ' ')
  echo "  $label: $count 个文件"
  if [ "$count" -gt 0 ]; then
    find "$dir" -type f -newer "$marker" 2>/dev/null | sort | head -"$max" | while IFS= read -r f; do
      echo "    - $f"
    done
    if [ "$count" -gt "$max" ]; then
      echo "    ...（其余 $((count - max)) 个省略）"
    fi
  fi
}
#---------

#---------
dir_size() { [ -d "$1" ] && du -sh "$1" 2>/dev/null | cut -f1 || echo "N/A"; }
file_size() { [ -f "$1" ] && du -h "$1" 2>/dev/null | cut -f1 || echo "N/A"; }
#---------

#---------
err_hint() {
  echo ""
  echo "❗ 错误: $1"
  if [ -n "$2" ]; then echo "   建议: $2"; fi
  echo ""
}
#---------

#---------
{
#---------
if ! command -v figlet >/dev/null 2>&1; then
  echo "→ 正在安装 figlet..."
  pkg install -y figlet >/dev/null 2>&1 || true
fi
#---------

#---------
if [ ! -f "$BANNER_FILE" ]; then
  figlet -f big "1Charizard" > "$BANNER_FILE" 2>/dev/null || echo "1Charizard" > "$BANNER_FILE"
fi
#---------

#---------
echo ""
sed '/^$/d' "$BANNER_FILE"
echo ""
echo "============================================"
echo "  APK 交互式构建脚本   v$SCRIPT_VERSION"
echo "  构建时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "  工具链目录: $ROOT_DIR"
echo "  产出目录:   $SHARED_ROOT"
echo "============================================"
echo ""
#---------

#---------
check_update
echo ""
echo "请粘贴项目根目录路径（含 gradlew / build.gradle 的那一层），回车："
read -r RAW
SRC="$(clean "$RAW")"
#---------

#---------
if [ -z "$SRC" ]; then echo "未输入路径，退出。"; exit 1; fi
if [ ! -d "$SRC" ]; then
  err_hint "目录不存在: $SRC" "确认路径是否正确"
  exit 1
fi
if [ ! -r "$SRC" ]; then err_hint "目录不可读: $SRC" "检查存储权限"; exit 1; fi
#---------

#---------
PROJECT_NAME="$(basename "$SRC")"
WORK_DIR="$SHARED_ROOT/$PROJECT_NAME"
START_TIME=$(date +%s)

echo ""
echo "源目录:     $SRC"
echo "工作目录:   $WORK_DIR"
echo "工具链目录: $ROOT_DIR"
echo ""
#---------

#---------
echo "→ 清理上次构建残留，避免脏缓存污染..."
rm -rf "$WORK_DIR"               2>/dev/null || true
rm -rf "$CT_TMP"                 2>/dev/null || true
rm -f  "$MARKER_FILE"            2>/dev/null || true
rm -rf "$GRADLE_HOME_DIR/caches/build-cache-1" 2>/dev/null || true
rm -rf "$GRADLE_HOME_DIR/caches/transforms-3"  2>/dev/null || true
rm -rf "$GRADLE_HOME_DIR/caches/journal-1"     2>/dev/null || true
echo "  ✓ 已清理: $WORK_DIR  ct_tmp  .build_marker"
echo "  ✓ 已清理: build-cache-1  transforms-3  journal-1"
echo "  ✓ 已保留: modules-2(依赖)  wrapper  android-sdk  历史项目"
echo ""
#---------

#---------
echo "→ 清理旧版本遗留的工作副本（私有目录内）..."
[ -d "$ROOT_DIR/项目" ] && rm -rf "$ROOT_DIR/项目" && echo "  ✓ 已清理: $ROOT_DIR/项目 (旧版遗留)"
for d in "$ROOT_DIR"/*/; do
  [ -d "$d" ] || continue
  case "$(basename "$d")" in
    android-sdk|.gradle|ct_tmp) continue ;;
  esac
  if [ -f "$d/gradlew" ] || [ -f "$d/build.gradle" ]; then
    rm -rf "$d"
    echo "  ✓ 已清理: $d (旧版项目副本)"
  fi
done
echo ""
#---------

#---------
echo "=== [1/7] 复制源码到共享存储工作目录 ==="
rm -rf "$WORK_DIR"
mkdir -p "$SHARED_ROOT"
if cp -r "$SRC" "$WORK_DIR"; then
  SRC_COPY_COUNT=$(find "$WORK_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')
  SRC_COPY_SIZE=$(dir_size "$WORK_DIR")
  echo "复制完成：$SRC  →  $WORK_DIR"
  echo "  → 共 $SRC_COPY_COUNT 个文件，$SRC_COPY_SIZE"
else
  err_hint "复制失败" "检查存储权限和空间"
  exit 1
fi
#---------

#---------
echo "=== [2/7] 检查基础依赖 ==="
if ! pkg update -y >/dev/null 2>&1; then
  echo "  ⚠️  pkg update 失败（可能网络慢），继续尝试安装..."
fi
if ! pkg install -y wget unzip zip openjdk-17 aapt git >/dev/null 2>&1; then
  err_hint "基础依赖安装失败" "运行 termux-change-repo 换镜像后重试"
  exit 1
fi
JAVA_BIN=$(command -v java 2>/dev/null || echo "未找到")
AAPT2_PATH="$(command -v aapt2 2>/dev/null || echo "$PREFIX/bin/aapt2")"
echo "依赖就绪"
echo "  → JDK:   $JAVA_BIN"
echo "  → aapt2: $AAPT2_PATH"
if [ "$JAVA_BIN" = "未找到" ]; then
  err_hint "找不到 java" "运行 pkg install openjdk-17"
  exit 1
fi
#---------

#---------
echo "=== [3/7] 配置 Android SDK ==="
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
SDK_DOWNLOADED=0
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  echo "下载 SDK 命令行工具..."
  mkdir -p "$ANDROID_HOME"
  cd "$ANDROID_HOME"
  if ! wget -q "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" -O cmdline-tools.zip; then
    err_hint "SDK 下载失败" "检查网络能否访问 dl.google.com"
    exit 1
  fi
  rm -rf "$CT_TMP"; mkdir -p "$CT_TMP"
  unzip -q cmdline-tools.zip -d "$CT_TMP"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv "$CT_TMP/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf "$CT_TMP" cmdline-tools.zip
  SDK_DOWNLOADED=1
  echo "SDK 命令行工具下载完成：$ANDROID_HOME/cmdline-tools/latest"
else
  echo "SDK 已存在，跳过下载"
fi
echo "  → SDK 位置：$ANDROID_HOME"
#---------

#---------
echo "=== [4/7] 接受 SDK 许可 ==="
yes | sdkmanager --licenses >/dev/null 2>&1 || true
echo "许可已接受"
#---------

#---------
echo "=== [5/7] 安装 SDK 组件 ==="
if ! sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0" >/dev/null 2>&1; then
  echo "  ⚠️  SDK 组件安装可能失败，编译报找不到平台时手动执行："
  echo "     sdkmanager \"platforms;android-XX\""
fi
echo "组件就绪"
#---------

#---------
echo "=== [6/7] 配置 AAPT2 override ==="
if [ -x "$AAPT2_PATH" ]; then
  grep -v "android.aapt2FromMavenOverride" "$GRADLE_HOME_DIR/gradle.properties" > "$GRADLE_HOME_DIR/gradle.properties.tmp" 2>/dev/null || true
  mv "$GRADLE_HOME_DIR/gradle.properties.tmp" "$GRADLE_HOME_DIR/gradle.properties" 2>/dev/null || true
  echo "android.aapt2FromMavenOverride=$AAPT2_PATH" >> "$GRADLE_HOME_DIR/gradle.properties"
  echo "  → aapt2 override 写入：$GRADLE_HOME_DIR/gradle.properties"
fi
#---------

#---------
echo "=== [7/7] 编译 APK（工作目录在共享存储） ==="
cd "$WORK_DIR"
[ -f gradle.properties ] || touch gradle.properties
grep -q "org.gradle.jvmargs" gradle.properties || echo "org.gradle.jvmargs=-Xmx2g" >> gradle.properties

BUILD_MARKER="$MARKER_FILE"
touch "$BUILD_MARKER"

BUILD_START=$(date +%s)
BUILD_OK=0
if [ -f "./gradlew" ]; then
  echo "构建命令：bash ./gradlew assembleDebug --no-daemon"
  if bash ./gradlew assembleDebug --no-daemon; then BUILD_OK=1; fi
else
  echo "构建命令：gradle assembleDebug --no-daemon"
  if gradle assembleDebug --no-daemon; then BUILD_OK=1; fi
fi
BUILD_ELAPSED=$(( $(date +%s) - BUILD_START ))
#---------

#---------
if [ $BUILD_OK -eq 0 ]; then
  echo ""
  echo "❗ 构建失败，常见原因排查："
  echo "   1. SDK 版本不匹配 → 看 build.gradle 的 compileSdk，手动 sdkmanager \"platforms;android-XX\""
  echo "   2. AGP/Gradle 版本不兼容 → 检查项目 build.gradle"
  echo "   3. 依赖仓库 404 → 检查项目 build.gradle 的 repositories"
  echo "   4. 内存不足 → 把 gradle.properties 的 -Xmx2g 调到 -Xmx1g"
  echo "   5. 含 NDK/C++ → 手机端基本不可行"
  echo "   6. 共享存储 IO 权限问题 → 确认 termux-setup-storage 授权"
  echo "   完整日志: $LOG_FILE"
  echo ""
  echo "猜你可能需要清理依赖缓存（modules-2），可能解决依赖损坏导致的构建失败："
  echo "  rm -rf \"$GRADLE_HOME_DIR/caches/modules-2\" 2>/dev/null || true"
  echo ""
  echo "  ⚠️  注意：清理后下次编译要重新下载所有依赖（数百 MB），耗时较长"
  printf "是否立即清理依赖缓存？[y/N]（直接回车跳过）："
  read -r CLEAN_ANS
  case "$CLEAN_ANS" in
    y|Y|yes|YES)
      echo "→ 正在清理 modules-2 ..."
      if rm -rf "$GRADLE_HOME_DIR/caches/modules-2" 2>/dev/null; then
        echo "  ✓ 已清理，下次运行会重新下载依赖"
      else
        echo "  ⚠️  清理失败，可手动执行：rm -rf $GRADLE_HOME_DIR/caches/modules-2"
      fi
      ;;
    *)
      echo "  → 跳过清理"
      ;;
  esac
  echo ""
fi
#---------

#---------
echo ""
echo "=== 查找 APK ==="
APK_FILE=$(find "$WORK_DIR" -name "*.apk" 2>/dev/null | grep -E "debug|release" | head -1)
[ -z "$APK_FILE" ] && APK_FILE=$(find "$WORK_DIR" -name "*.apk" 2>/dev/null | head -1)
APK_NAME=""; APK_SIZE=""; APK_TOP=""
if [ -n "$APK_FILE" ]; then
  APK_NAME="$(basename "$APK_FILE")"
  APK_SIZE="$(file_size "$APK_FILE")"
  echo "找到 APK：$APK_FILE（$APK_SIZE）"
  if [ "$APK_FILE" != "$WORK_DIR/$APK_NAME" ]; then
    if cp "$APK_FILE" "$WORK_DIR/$APK_NAME" 2>/dev/null; then
      APK_TOP="$WORK_DIR/$APK_NAME"
      echo "  复制到项目根：→ $APK_TOP"
    fi
  else
    APK_TOP="$APK_FILE"
  fi
else
  echo "未找到 APK（构建可能失败）"
fi
#---------

#---------
TOTAL_ELAPSED=$(( $(date +%s) - START_TIME ))

echo ""
echo "=========================================="
echo "  汇总报告"
echo "=========================================="
echo ""
echo "【一、目录与输入】"
echo "  原始源码路径:     $SRC"
echo "  产出目录:         $WORK_DIR"
echo "  工具链目录:       $ROOT_DIR"
echo "  复制动作:         $SRC  →  $WORK_DIR（$SRC_COPY_COUNT 个文件，$SRC_COPY_SIZE）"
echo "  说明:             所有编译产出均在产出目录内"
echo ""

echo "【二、使用的工具与关键文件】"
echo "  JDK (java):       $JAVA_BIN"
echo "  aapt2:            $AAPT2_PATH"
echo "  sdkmanager:       $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
echo "  Android SDK 根:   $ANDROID_HOME"
echo "  Gradle 用户目录:  $GRADLE_HOME_DIR"
echo "  Gradle 全局配置:  $GRADLE_HOME_DIR/gradle.properties"
echo "  项目 gradlew:     $WORK_DIR/gradlew"
echo "  项目 build.gradle:       $WORK_DIR/build.gradle"
echo "  模块 build.gradle:       $WORK_DIR/app/build.gradle"
echo "  项目 settings.gradle:    $WORK_DIR/settings.gradle"
echo "  项目 gradle.properties:  $WORK_DIR/gradle.properties"
echo ""

echo "【三、输出产物路径】"
if [ -n "$APK_FILE" ]; then
  echo "  APK 原始产物:         $APK_FILE"
  echo "  APK 副本(项目根):     $APK_TOP"
  echo "  APK 大小:             $APK_SIZE"
else
  echo "  （未生成 APK）"
fi
echo ""

echo "【四、构建中间产物目录】"
echo "  完整构建输出:     $WORK_DIR/app/build/"
echo "  APK 输出目录:     $WORK_DIR/app/build/outputs/apk/"
echo "  报告目录:         $WORK_DIR/app/build/reports/"
echo "  app/build 大小:   $(dir_size "$WORK_DIR/app/build")"
echo ""

echo "【五、工具链与缓存目录】"
echo "  工具链目录:       $ROOT_DIR/（$(dir_size "$ROOT_DIR")）"
echo "    - SDK:          $ANDROID_HOME/（$(dir_size "$ANDROID_HOME")）"
echo "    - Gradle 缓存:  $GRADLE_HOME_DIR/（$(dir_size "$GRADLE_HOME_DIR")）"
echo "    - ct_tmp:       $CT_TMP/"
echo "  Gradle caches:    $GRADLE_HOME_DIR/caches/（$(dir_size "$GRADLE_HOME_DIR/caches")）"
echo "  Gradle wrapper:   $GRADLE_HOME_DIR/wrapper/（$(dir_size "$GRADLE_HOME_DIR/wrapper")）"
echo "  Gradle daemon:    $GRADLE_HOME_DIR/daemon/"
echo "  Gradle native:    $GRADLE_HOME_DIR/native/"
echo "  注: 工具链目录放私有存储（SDK/Gradle 需执行权限和快速 IO）"
echo ""

echo "【六、本次构建过程新增文件】"
list_newer "$WORK_DIR/app/build" "$BUILD_MARKER" "项目构建输出 (app/build)" 20
list_newer "$GRADLE_HOME_DIR/caches/modules-2" "$BUILD_MARKER" "Gradle 依赖缓存 (modules-2)" 15
list_newer "$GRADLE_HOME_DIR/caches/transforms-3" "$BUILD_MARKER" "Gradle 转换缓存 (transforms-3)" 10
list_newer "$GRADLE_HOME_DIR/caches/build-cache-1" "$BUILD_MARKER" "Gradle 构建缓存 (build-cache-1)" 10
list_newer "$GRADLE_HOME_DIR/wrapper/dists" "$BUILD_MARKER" "Gradle 发行版缓存" 5
list_newer "$GRADLE_HOME_DIR/daemon" "$BUILD_MARKER" "Gradle daemon 日志" 10
if [ $SDK_DOWNLOADED -eq 1 ]; then
  list_newer "$ANDROID_HOME" "$BUILD_MARKER" "Android SDK 新增文件" 15
fi
echo ""
#---------

#---------
echo "=========================================="
echo "  大总结"
echo "=========================================="
echo ""
echo "• 构建输入:         $SRC"
echo "• 产出目录:         $WORK_DIR"
echo "• 工具链目录:       $ROOT_DIR"
echo "• 构建工具:         Gradle assembleDebug，JDK 17，Android SDK"
echo "• SDK 组件:         platform-tools, platforms;android-34, build-tools;34.0.0"
echo "• AAPT2:            $AAPT2_PATH"
if [ -n "$APK_FILE" ]; then
  echo "• 构建产物:         $APK_NAME（$APK_SIZE）"
  echo "• 产物最终位置:     $APK_TOP"
  echo "• 原始产物位置:     $APK_FILE"
else
  echo "• 构建产物:         未找到 APK（可能失败）"
fi
echo "• 构建状态:         $([ $BUILD_OK -eq 1 ] && echo '成功' || echo '失败')"
echo "• 编译耗时:         ${BUILD_ELAPSED} 秒"
echo "• 全流程耗时:       ${TOTAL_ELAPSED} 秒"
echo "• 项目产出目录大小: $(dir_size "$WORK_DIR")"
echo "• 项目构建目录大小: $(dir_size "$WORK_DIR/app/build")"
echo "• 工具链目录大小:   $(dir_size "$ROOT_DIR")"
echo "• Gradle 缓存大小:  $(dir_size "$GRADLE_HOME_DIR/caches")"
echo "• SDK 大小:         $(dir_size "$ANDROID_HOME")"
echo "• 完整日志:         $LOG_FILE"
echo ""
if [ -n "$APK_FILE" ]; then
  echo "APK 位置：手机文件管理器 → termux-apk-builder/$(basename "$WORK_DIR")/$APK_NAME"
fi
echo ""
echo "=========================================="
echo "  全部完成"
echo "=========================================="
#---------
} 2>&1 | tee "$LOG_FILE"