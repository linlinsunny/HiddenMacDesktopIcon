# HiddenME / 隐藏桌面图标

> 双击 macOS 桌面空白处，隐藏 / 显示桌面上所有图标。

---

## English

### What it does

HiddenME is a menu bar app for macOS. Double-click an empty area of the desktop to hide all desktop icons instantly. Double-click again to show them back.

### Features

- **Double-click desktop** to toggle hiding/showing all desktop icons.
- **Menu bar icon** for manual toggle.
- **About window** with app description and a button to visit the official website.
- Runs as a background menu bar app (no Dock icon).

### Requirements

- macOS 13.0 or later
- Accessibility permission (required to listen for global mouse events)

### Installation

1. Download `hiddenME.app` from the [Releases](https://github.com/linlinsunny/HiddenMacDesktopIcon/releases) page.
2. Copy it to `/Applications`.
3. Open **System Settings > Privacy & Security > Accessibility**.
4. Add `HiddenME` and enable it.
5. Double-click `hiddenME.app` to launch. A menu bar icon will appear.

### Usage

- **Double-click** anywhere on the desktop → hides/shows all desktop icons.
- **Click the menu bar icon** → select "隐藏桌面图标 / 显示桌面图标" to toggle manually.
- **Click About** → click "访问官网" to open https://sunnydodo.top.

### Build from Source

```bash
git clone https://github.com/linlinsunny/HiddenMacDesktopIcon.git
cd HiddenMacDesktopIcon
swift build -c release --product hiddenME
bash build.sh
```

The `.app` bundle will be generated in the project root.

### Notes

- Each toggle restarts Finder (`killall Finder`), so the desktop may flicker briefly.
- This app detects double-clicks globally, not strictly "empty desktop area". Double-clicking a desktop icon may both open it and trigger the toggle.
- Ad-hoc signed. If Gatekeeper blocks it, allow it in System Settings > Privacy & Security.

---

## 中文（简体）

### 功能介绍

HiddenME 是一款 macOS 菜单栏工具。双击桌面空白处，即可隐藏桌面上所有图标；再次双击即可恢复显示。

### 主要功能

- **双击桌面**：切换桌面图标的显示/隐藏状态。
- **菜单栏图标**：手动隐藏或显示桌面图标。
- **关于窗口**：显示应用简介，并提供“访问官网”按钮，跳转至 https://sunnydodo.top。
- 后台运行，无 Dock 图标。

### 系统要求

- macOS 13.0 或更高版本
- 需开启“辅助功能”权限（用于监听全局鼠标事件）

### 安装方法

1. 从 [Releases](https://github.com/linlinsunny/HiddenMacDesktopIcon/releases) 页面下载 `hiddenME.app`。
2. 将其拷贝到 `/Applications`。
3. 打开 **系统设置 > 隐私与安全性 > 辅助功能**。
4. 添加 HiddenME 并开启权限。
5. 双击运行 `hiddenME.app`，菜单栏将出现图标。

### 使用方法

- **双击桌面空白处**：隐藏/显示所有桌面图标。
- **点击菜单栏图标**：选择“隐藏桌面图标”或“显示桌面图标”手动切换。
- **点击关于**：在弹窗中点击“访问官网”打开 https://sunnydodo.top。

### 从源码编译

```bash
git clone https://github.com/linlinsunny/HiddenMacDesktopIcon.git
cd HiddenMacDesktopIcon
swift build -c release --product hiddenME
bash build.sh
```

`.app` 包将生成在项目根目录。

### 注意事项

- 每次切换都会重启 Finder（`killall Finder`），桌面可能会短暂闪烁。
- 本程序监听全局双击，不限于“桌面空白处”。双击桌面图标时，可能会同时打开图标并触发隐藏/显示。
- 采用 ad-hoc 签名。若被 Gatekeeper 拦截，请在“系统设置 > 隐私与安全性”中允许运行。

---

### License

MIT License

### Official Website

https://sunnydodo.top
