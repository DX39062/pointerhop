import AppKit
import PointerHopCore
import ServiceManagement

@MainActor
final class SettingsWindowController: NSWindowController {
  private let settings: SettingsStore
  private let permissionLabel = NSTextField(labelWithString: "")
  private let launchAtLoginButton = NSButton(
    checkboxWithTitle: "Launch at login", target: nil, action: nil)
  private let recorder: ShortcutRecorderControl

  init(settings: SettingsStore) {
    self.settings = settings
    recorder = ShortcutRecorderControl(shortcut: settings.shortcut)

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 500, height: 300),
      styleMask: [.titled, .closable],
      backing: .buffered,
      defer: false
    )
    window.title = "PointerHop Settings"
    window.isReleasedWhenClosed = false
    window.center()
    super.init(window: window)
    buildInterface()
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { nil }

  override func showWindow(_ sender: Any?) {
    refresh()
    super.showWindow(sender)
    NSApplication.shared.activate(ignoringOtherApps: true)
    window?.makeKeyAndOrderFront(sender)
  }

  func refresh() {
    recorder.shortcut = settings.shortcut
    permissionLabel.stringValue =
      AccessibilityPermission.isGranted
      ? "Accessibility permission granted"
      : "Accessibility permission required"
    permissionLabel.textColor = AccessibilityPermission.isGranted ? .systemGreen : .systemOrange
    launchAtLoginButton.state = SMAppService.mainApp.status == .enabled ? .on : .off
  }

  private func buildInterface() {
    guard let contentView = window?.contentView else { return }

    let title = NSTextField(labelWithString: "Jump to another display")
    title.font = .systemFont(ofSize: 20, weight: .semibold)

    let description = NSTextField(
      wrappingLabelWithString:
        "Hold the shortcut, then press the label shown on the destination display. PointerHop restores the last pointer position and activates its frontmost window."
    )
    description.textColor = .secondaryLabelColor

    let shortcutLabel = NSTextField(labelWithString: "Global shortcut")
    shortcutLabel.font = .systemFont(ofSize: 13, weight: .medium)
    recorder.onChange = { [weak self] shortcut in
      self?.settings.shortcut = shortcut
    }

    let permissionButton = NSButton(
      title: "Request Permission", target: self, action: #selector(requestPermission))

    launchAtLoginButton.target = self
    launchAtLoginButton.action = #selector(toggleLaunchAtLogin)

    let resetButton = NSButton(
      title: "Reset Shortcut", target: self, action: #selector(resetShortcut))

    let shortcutRow = NSStackView(views: [shortcutLabel, recorder, resetButton])
    shortcutRow.orientation = .horizontal
    shortcutRow.alignment = .centerY
    shortcutRow.spacing = 12
    shortcutLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

    let permissionRow = NSStackView(views: [permissionLabel, permissionButton])
    permissionRow.orientation = .horizontal
    permissionRow.alignment = .centerY
    permissionRow.spacing = 12
    permissionLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

    let stack = NSStackView(views: [
      title, description, shortcutRow, permissionRow, launchAtLoginButton,
    ])
    stack.orientation = .vertical
    stack.alignment = .leading
    stack.spacing = 18
    stack.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(stack)

    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 28),
      stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -28),
      stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 26),
      description.widthAnchor.constraint(equalTo: stack.widthAnchor),
      shortcutRow.widthAnchor.constraint(equalTo: stack.widthAnchor),
      permissionRow.widthAnchor.constraint(equalTo: stack.widthAnchor),
    ])
  }

  @objc private func requestPermission() {
    AccessibilityPermission.request()
    refresh()
  }

  @objc private func toggleLaunchAtLogin() {
    do {
      if launchAtLoginButton.state == .on {
        try SMAppService.mainApp.register()
      } else {
        try SMAppService.mainApp.unregister()
      }
    } catch {
      launchAtLoginButton.state = SMAppService.mainApp.status == .enabled ? .on : .off
      let alert = NSAlert(error: error)
      alert.runModal()
    }
  }

  @objc private func resetShortcut() {
    settings.shortcut = GlobalShortcut(
      keyCode: 49,
      modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask
    )
    refresh()
  }
}
