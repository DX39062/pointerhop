import CoreGraphics
import Foundation
import PointerHopCore

@MainActor
final class SettingsStore {
  static let shortcutDidChange = Notification.Name("PointerHopShortcutDidChange")

  private enum Key {
    static let shortcut = "globalShortcut"
    static let pointerHistory = "pointerHistory"
  }

  private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  var shortcut: GlobalShortcut {
    get {
      guard
        let data = defaults.data(forKey: Key.shortcut),
        let value = try? JSONDecoder().decode(GlobalShortcut.self, from: data)
      else {
        return GlobalShortcut(
          keyCode: 49,
          modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask
        )
      }
      return value
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        defaults.set(data, forKey: Key.shortcut)
        NotificationCenter.default.post(name: Self.shortcutDidChange, object: newValue)
      }
    }
  }

  var pointerHistory: [String: NormalizedPoint] {
    get {
      guard
        let data = defaults.data(forKey: Key.pointerHistory),
        let value = try? JSONDecoder().decode([String: NormalizedPoint].self, from: data)
      else { return [:] }
      return value
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        defaults.set(data, forKey: Key.pointerHistory)
      }
    }
  }
}
