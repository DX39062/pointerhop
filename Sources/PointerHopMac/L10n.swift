import Foundation

enum L10n {
  static let appAccessibilityDescription = text(
    "app.accessibility_description",
    fallback: "PointerHop 鼠标跨屏工具"
  )
  static let menuTriggerKey = text("menu.trigger_key", fallback: "触发按键")
  static let menuSettings = text("menu.settings", fallback: "设置…")
  static let menuQuit = text("menu.quit", fallback: "退出 PointerHop")
  static let menuAccessibilityGranted = text(
    "menu.accessibility_granted",
    fallback: "辅助功能权限：已授权"
  )
  static let menuGrantAccessibility = text(
    "menu.grant_accessibility",
    fallback: "授予辅助功能权限…"
  )

  static let settingsWindowTitle = text("settings.window_title", fallback: "PointerHop 设置")
  static let settingsHeading = text("settings.heading", fallback: "快速跳转到其他显示器")
  static let settingsDescription = text(
    "settings.description",
    fallback:
      "长按一个触发键，再按下目标显示器上显示的标识。PointerHop 会恢复该显示器上次的鼠标位置，并激活最前方的窗口。应用运行期间，触发键将由 PointerHop 接管。"
  )
  static let settingsHoldTriggerKey = text(
    "settings.hold_trigger_key",
    fallback: "长按触发键"
  )
  static let settingsRequestPermission = text(
    "settings.request_permission",
    fallback: "请求权限"
  )
  static let settingsResetTrigger = text("settings.reset_trigger", fallback: "重置触发键")
  static let settingsLaunchAtLogin = text("settings.launch_at_login", fallback: "开机时启动")
  static let settingsAccessibilityGranted = text(
    "settings.accessibility_granted",
    fallback: "辅助功能权限已授予"
  )
  static let settingsAccessibilityRequired = text(
    "settings.accessibility_required",
    fallback: "需要授予辅助功能权限"
  )

  static let recorderPressOneKey = text("recorder.press_one_key", fallback: "请按下一个按键…")
  static let keySpace = text("key.space", fallback: "空格键")
  static let keyEscape = text("key.escape", fallback: "Esc")
  static let keyRightCommand = text("key.right_command", fallback: "右 Command")
  static let keyLeftCommand = text("key.left_command", fallback: "左 Command")
  static let keyLeftShift = text("key.left_shift", fallback: "左 Shift")
  static let keyRightShift = text("key.right_shift", fallback: "右 Shift")
  static let keyLeftOption = text("key.left_option", fallback: "左 Option")
  static let keyRightOption = text("key.right_option", fallback: "右 Option")
  static let keyLeftControl = text("key.left_control", fallback: "左 Control")
  static let keyRightControl = text("key.right_control", fallback: "右 Control")
  static let keyFunction = text("key.function", fallback: "Fn")

  static func menuHold(keyName: String) -> String {
    format("menu.hold_key_format", fallback: "长按：%@", keyName)
  }

  static func unknownKey(_ keyCode: UInt16) -> String {
    format("key.unknown_format", fallback: "按键 %@", String(keyCode))
  }

  private static func text(_ key: String, fallback: String) -> String {
    NSLocalizedString(key, bundle: .main, value: fallback, comment: "")
  }

  private static func format(_ key: String, fallback: String, _ argument: String) -> String {
    String(format: text(key, fallback: fallback), argument)
  }
}
