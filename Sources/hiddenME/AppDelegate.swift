import Cocoa
import Carbon

class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - UI

    var statusItem: NSStatusItem?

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

        var keyCode: UInt32 {
            switch self {
            case .optionCommandD: return 0x02  // D
            case .controlOptionCommandH: return 0x04  // H
            case .disabled: return 0
            }
        }

        var modifiers: UInt32 {
            switch self {
            case .optionCommandD:
                return 0x40000 | 0x100000   // option + command
            case .controlOptionCommandH:
                return 0x20000 | 0x40000 | 0x100000  // control + option + command
            case .disabled:
                return 0
            }
        }
    }

    private let defaultsKey = "com.hiddenme.hotKeyPreset"
    private var currentPreset: HotKeyPreset = .optionCommandD

    // MARK: - Carbon 热键句柄

    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    // MARK: - 桌面状态

    private var isDesktopHidden = false

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)

        loadHotKeySettings()
        setupStatusItem()
        registerGlobalHotKey()

        isDesktopHidden = DesktopManager.isDesktopHidden()
        updateMenuTitle()
    }

    func applicationWillTerminate(_ notification: Notification) {
        unregisterGlobalHotKey()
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

    // MARK: - 热键注册（Carbon 全局热键）

    private func loadHotKeySettings() {
        if let raw = UserDefaults.standard.string(forKey: defaultsKey),
           let preset = HotKeyPreset(rawValue: raw) {
            currentPreset = preset
        }
    }

    private func saveHotKeySettings() {
        UserDefaults.standard.set(currentPreset.rawValue, forKey: defaultsKey)
    }

    private func registerGlobalHotKey() {
        unregisterGlobalHotKey()

        guard currentPreset != .disabled else {
            updateMenuTitle()
            return
        }

        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(
            currentPreset.keyCode,
            currentPreset.modifiers,
            EventHotKeyID(signature: 0x484D452D, id: 1),  // 'HME-'
            GetMainEventLoop(),
            0,
            &ref
        )

        if status == noErr {
            hotKeyRef = ref

            var eventType = EventTypeSpec(
                eventClass: OSType(kEventClassKeyboard),
                eventKind: OSType(kEventHotKeyPressed)
            )
            InstallEventHandler(
                GetMainEventLoop(),
                { (_, event, userData) -> OSStatus in
                    let delegate = NSApplication.shared.delegate as? AppDelegate
                    delegate?.toggleDesktop()
                    return noErr
                },
                1,
                &eventType,
                nil,
                &eventHandlerRef
            )
        }

        updateMenuTitle()
    }

    private func unregisterGlobalHotKey() {
        if let ref = eventHandlerRef {
            RemoveEventHandler(ref)
            eventHandlerRef = nil
        }
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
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
        registerGlobalHotKey()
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
        unregisterGlobalHotKey()
        NSApplication.shared.terminate(nil)
    }

    private func updateMenuTitle() {
        guard let menu = statusItem?.menu else { return }
        if let item = menu.items.first {
            item.title = isDesktopHidden ? "显示桌面图标" : "隐藏桌面图标"
        }
    }
}