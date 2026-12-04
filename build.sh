#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="hiddenME.app"
APP_PATH="$PROJECT_DIR/$APP_NAME"
CONTENTS="$APP_PATH/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

echo "=== HiddenME 构建脚本 ==="
echo "项目目录: $PROJECT_DIR"

# 1. 使用 SwiftPM 构建可执行文件
echo "[1/4] 编译 Swift 代码..."
swift build -c release --product hiddenME

# 2. 清理旧的 .app
echo "[2/4] 清理旧版本..."
rm -rf "$APP_PATH"
mkdir -p "$MACOS" "$RESOURCES"

# 3. 复制可执行文件
BUILD_PRODUCT="$PROJECT_DIR/.build/release/hiddenME"
if [ ! -f "$BUILD_PRODUCT" ]; then
    echo "错误: 找不到编译产物 $BUILD_PRODUCT"
    exit 1
fi
cp "$BUILD_PRODUCT" "$MACOS/hiddenME"
chmod +x "$MACOS/hiddenME"

# 4. 复制 Info.plist
cp "$PROJECT_DIR/Sources/hiddenME/Info.plist" "$CONTENTS/Info.plist"

# 5. (可选)  ad-hoc 签名，使其可以运行而不受 Gatekeeper 拦截
# 如果不签名，首次运行可能需要在系统设置中允许
echo "[3/4] 代码签名 (ad-hoc)..."
codesign --sign - --force "$APP_PATH" 2>/dev/null || echo "  (跳过签名，如需运行请手动允许)"

# 6. 完成
echo "[4/4] 构建完成!"
echo ""
echo "应用程序位置: $APP_PATH"
echo ""
echo "=== 首次运行前的重要设置 ==="
echo "1. 将 $APP_NAME 拖到 /Applications"
echo "2. 打开 系统设置 > 隐私与安全性 > 辅助功能"
echo "3. 添加 HiddenME 并开启权限（否则无法监听全局鼠标双击）"
echo "4. 双击运行 HiddenME，菜单栏会出现图标"
echo "5. 按下快捷键（默认 ⌥⌘D，可在菜单中更改）即可隐藏/显示桌面图标"
echo ""
