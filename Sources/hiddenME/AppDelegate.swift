import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - UI

    var statusItem: NSStatusItem?

    // MARK: - 全局事件监听

    var eventMonitor: Any?

    // MARK: - 快捷键设置

    private enum HotKeyPreset: String, CaseIterable {
        case optionCommandD = "optionCommandD"
        case controlOptionCommandH = "controlOptionCommandH"
        case disabled = "disabled"

        var title: String {
            switch self {
            case .optionCommandD: return "⌥⌘D"
            case .controlOptionCommandH: return "⌃⌥⌘H"
            case .disabled: return "已禁用"
            }
        }

        var keyCode: UInt16 {
            switch self {
            case .optionCommandD: return 0x02  // D
            case .controlOptionCommandH: return 0x04  // H
            case .disabled: return 0
            }
        }

        var modifierFlags: NSEvent.ModifierFlags {
            switch self {
            case .optionCommandD:
                return [.option, .command]
            case .controlOptionCommandH:
                return [.control, .option, .command]
            case .disabled:
                return []
            }
        }
    }

    private let defaultsKey = "com.hiddenme.hotKeyPreset"
    private var currentPreset: HotKeyPreset = .optionCommandD

    // MARK: - 桌面状态

    private var isDesktopHidden = false

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)

        loadHotKeySettings()
        setupStatusItem()
        startGlobalEventMonitor()

        isDesktopHidden = DesktopManager.isDesktopHidden()
        updateMenuTitle()
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopGlobalEventMonitor()
    }

    // MARK: - Setup

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "desktopcomputer", accessibilityDescription: "HiddenME")
            button.target = self
            button.action = #selector(toggleDesktop)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        // 切换桌面
        menu.addItem(NSMenuItem(
            title: isDesktopHidden ? "显示桌面图标" : "隐藏桌面图标",
            action: #selector(toggleDesktop),
            keyEquivalent: ""
        ))

        // 快捷键子菜单
        let hotKeyMenu = NSMenu()
        hotKeyMenu.title = "快捷键"

        for preset in HotKeyPreset.allCases {
            let item = NSMenuItem(
                title: preset.title,
                action: #selector(selectHotKey(_:)),
                keyEquivalent: ""
            )
            item.tag = preset.rawValue.hashValue
            item.representedObject = preset.rawValue
            if preset == currentPreset {
                item.state = .on
            }
            hotKeyMenu.addItem(item)
        }

        let hotKeyTitleItem = NSMenuItem(title: "快捷键", action: nil, keyEquivalent: "")
        menu.addItem(hotKeyTitleItem)
        menu.setSubmenu(hotKeyMenu, for: hotKeyTitleItem)

        menu.addItem(NSMenuItem.separator())

        // 关于
        menu.addItem(NSMenuItem(
            title: "关于",
            action: #selector(showAbout),
            keyEquivalent: ""
        ))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出 HiddenME", action: #selector(quit), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    // MARK: - 全局按键监听（NSEvent，替代 Carbon，更稳定）

    private func loadHotKeySettings() {
        if let raw = UserDefaults.standard.string(forKey: defaultsKey),
           let preset = HotKeyPreset(rawValue: raw) {
            currentPreset = preset
        }
    }

    private func saveHotKeySettings() {
        UserDefaults.standard.set(currentPreset.rawValue, forKey: defaultsKey)
    }

    private func startGlobalEventMonitor() {
        stopGlobalEventMonitor()

        guard currentPreset != .disabled else {
            updateMenuTitle()
            return
        }

        // 监听全局按键按下，需要辅助功能权限
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleGlobalKeyDown(event)
        }
    }

    private func stopGlobalEventMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    private func handleGlobalKeyDown(_ event: NSEvent) {
        guard currentPreset != .disabled else { return }

        // 匹配预设的按键和修饰键
        let match = event.keyCode == currentPreset.keyCode
            && event.modifierFlags.contains(currentPreset.modifierFlags)

        if match {
            DispatchQueue.main.async {
                self.toggleDesktop()
            }
        }
    }

    // MARK: - Actions

    @objc private func toggleDesktop() {
        isDesktopHidden.toggle()
        DesktopManager.setDesktopHidden(isDesktopHidden)
        updateMenuTitle()
    }

    @objc private func selectHotKey(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let preset = HotKeyPreset(rawValue: raw) else { return }

        currentPreset = preset
        saveHotKeySettings()
        startGlobalEventMonitor()
        rebuildMenu()
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "HiddenME"
        alert.informativeText = "使用设置的快捷键，隐藏/显示桌面所有图标。\n\n需要辅助功能权限才能监听全局按键。"
        alert.addButton(withTitle: "访问官网")
        alert.addButton(withTitle: "好")

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            if let url = URL(string: "https://sunnydodo.top") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    @objc private func quit() {
        stopGlobalEventMonitor()
        NSApplication.shared.terminate(nil)
    }

    private func updateMenuTitle() {
        guard let menu = statusItem?.menu else { return }
        if let item = menu.items.first {
            item.title = isDesktopHidden ? "显示桌面图标" : "隐藏桌面图标"
        }
    }
}