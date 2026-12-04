import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - UI

    var statusItem: NSStatusItem?
    var eventMonitor: Any?

    // MARK: - 双击检测状态

    private var lastClickTime: TimeInterval = 0
    private var lastClickLocation: CGPoint = .zero

    private let doubleClickInterval: TimeInterval = 0.5   // 秒
    private let doubleClickDistance: CGFloat = 12.0       // 像素

    // MARK: - 桌面状态

    private var isDesktopHidden = false

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 禁止在 Dock 显示图标，仅菜单栏
        NSApplication.shared.setActivationPolicy(.accessory)

        setupStatusItem()
        setupGlobalEventMonitor()

        // 读取当前 Finder 桌面状态
        isDesktopHidden = DesktopManager.isDesktopHidden()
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

        let menu = NSMenu()
        menu.addItem(NSMenuItem(
            title: isDesktopHidden ? "显示桌面图标" : "隐藏桌面图标",
            action: #selector(toggleDesktop),
            keyEquivalent: ""
        ))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "关于", action: #selector(showAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出 HiddenME", action: #selector(quit), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    private func setupGlobalEventMonitor() {
        // 监听全局左键按下，用于检测桌面双击
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            self?.handleGlobalMouseDown(event)
        }
    }

    // MARK: - Event Handling

    private func handleGlobalMouseDown(_ event: NSEvent) {
        let now = CACurrentMediaTime()
        let location = event.locationInWindow

        let timeInterval = now - lastClickTime
        let dx = location.x - lastClickLocation.x
        let dy = location.y - lastClickLocation.y
        let distance = hypot(dx, dy)

        if timeInterval < doubleClickInterval && distance < doubleClickDistance {
            // 检测到双击
            DispatchQueue.main.async {
                self.toggleDesktop()
            }
        }

        lastClickTime = now
        lastClickLocation = location
    }

    // MARK: - Actions

    @objc private func toggleDesktop() {
        isDesktopHidden.toggle()
        DesktopManager.setDesktopHidden(isDesktopHidden)
        updateMenuTitle()
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "HiddenME"
        alert.informativeText = "双击桌面空白处，隐藏/显示桌面所有图标。\n\n需要辅助功能权限才能监听全局鼠标事件。"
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
        NSApplication.shared.terminate(nil)
    }

    private func updateMenuTitle() {
        guard let menu = statusItem?.menu else { return }
        if let item = menu.items.first {
            item.title = isDesktopHidden ? "显示桌面图标" : "隐藏桌面图标"
        }
    }
}