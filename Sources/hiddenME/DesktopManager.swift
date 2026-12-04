import Cocoa

class DesktopManager {

    private static let defaultsDomain = "com.apple.finder"
    private static let defaultsKey = "CreateDesktop"

    /// 当前桌面是否已隐藏
    static func isDesktopHidden() -> Bool {
        let obj = UserDefaults.standard.object(forKey: defaultsKey)
        if let boolValue = obj as? Bool {
            return !boolValue
        }
        // 默认桌面是显示的
        return false
    }

    /// 设置桌面隐藏/显示
    static func setDesktopHidden(_ hidden: Bool) {
        // false = 隐藏桌面图标，true = 显示桌面图标
        let value = hidden ? "false" : "true"
        runCommand("/usr/bin/defaults", arguments: ["write", defaultsDomain, defaultsKey, "-bool", value])

        // 重启 Finder 使设置生效
        runCommand("/usr/bin/killall", arguments: ["Finder"])
    }

    private static func runCommand(_ path: String, arguments: [String]) {
        let task = Process()
        task.launchPath = path
        task.arguments = arguments
        task.launch()
    }
}