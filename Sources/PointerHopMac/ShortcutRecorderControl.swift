import AppKit
import PointerHopCore

@MainActor
final class ShortcutRecorderControl: NSButton {
  static let recordingDidBegin = Notification.Name("PointerHopShortcutRecordingDidBegin")
  static let recordingDidEnd = Notification.Name("PointerHopShortcutRecordingDidEnd")

  var shortcut: GlobalShortcut {
    didSet { updateTitle() }
  }
  var onChange: ((GlobalShortcut) -> Void)?

  private var eventMonitor: Any?
  init(shortcut: GlobalShortcut) {
    self.shortcut = shortcut
    super.init(frame: .zero)
    bezelStyle = .rounded
    target = self
    action = #selector(beginRecording)
    setButtonType(.momentaryPushIn)
    updateTitle()
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { nil }

  @objc private func beginRecording() {
    guard eventMonitor == nil else { return }
    title = L10n.recorderPressOneKey
    highlight(true)
    NotificationCenter.default.post(name: Self.recordingDidBegin, object: self)

    eventMonitor = NSEvent.addLocalMonitorForEvents(
      matching: [.keyDown, .flagsChanged]
    ) { [weak self] event in
      guard let self else { return event }
      return self.handleRecordingEvent(event)
    }
  }

  private func handleRecordingEvent(_ event: NSEvent) -> NSEvent? {
    switch event.type {
    case .keyDown:
      if event.keyCode == 53 {
        finishRecording(with: nil)
        return nil
      }
      let value = GlobalShortcut(
        keyCode: UInt16(event.keyCode)
      )
      finishRecording(with: value)
      return nil

    case .flagsChanged:
      let keyCode = UInt16(event.keyCode)
      let modifierMask = GlobalShortcut.modifierMask(for: keyCode)
      if modifierMask != 0,
        UInt64(event.modifierFlags.rawValue) & modifierMask == modifierMask
      {
        finishRecording(with: GlobalShortcut(keyCode: keyCode))
      }
      return nil

    default:
      return event
    }
  }

  private func finishRecording(with newShortcut: GlobalShortcut?) {
    if let eventMonitor {
      NSEvent.removeMonitor(eventMonitor)
      self.eventMonitor = nil
    }
    highlight(false)
    if let newShortcut {
      shortcut = newShortcut
      onChange?(newShortcut)
    } else {
      updateTitle()
    }
    NotificationCenter.default.post(name: Self.recordingDidEnd, object: self)
  }

  private func updateTitle() {
    title = ShortcutFormatter.string(for: shortcut)
  }
}

enum ShortcutFormatter {
  static func string(for shortcut: GlobalShortcut) -> String {
    keyName(for: shortcut.keyCode)
  }

  private static func keyName(for keyCode: UInt16) -> String {
    let names: [UInt16: String] = [
      0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X",
      8: "C", 9: "V", 11: "B", 12: "Q", 13: "W", 14: "E", 15: "R",
      16: "Y", 17: "T", 18: "1", 19: "2", 20: "3", 21: "4", 22: "6",
      23: "5", 24: "=", 25: "9", 26: "7", 27: "-", 28: "8", 29: "0",
      31: "O", 32: "U", 34: "I", 35: "P", 36: "↩", 37: "L", 38: "J",
      40: "K", 45: "N", 46: "M", 48: "⇥", 49: L10n.keySpace, 51: "⌫",
      53: L10n.keyEscape, 54: L10n.keyRightCommand, 55: L10n.keyLeftCommand,
      56: L10n.keyLeftShift, 58: L10n.keyLeftOption, 59: L10n.keyLeftControl,
      60: L10n.keyRightShift, 61: L10n.keyRightOption, 62: L10n.keyRightControl,
      63: L10n.keyFunction, 123: "←", 124: "→", 125: "↓", 126: "↑",
    ]
    return names[keyCode] ?? L10n.unknownKey(keyCode)
  }
}
