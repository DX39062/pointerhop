import Foundation

public struct GlobalShortcut: Codable, Equatable, Sendable {
  public static let commandMask: UInt64 = 1 << 20
  public static let shiftMask: UInt64 = 1 << 17
  public static let controlMask: UInt64 = 1 << 18
  public static let optionMask: UInt64 = 1 << 19
  public static let functionMask: UInt64 = 1 << 23
  public static let rightOption = GlobalShortcut(keyCode: 61)

  public var keyCode: UInt16
  public var modifiers: UInt64

  public init(keyCode: UInt16) {
    self.keyCode = keyCode
    self.modifiers = Self.modifierMask(for: keyCode)
  }

  public var isModifierKey: Bool { modifiers != 0 }

  public var isSingleKeyConfiguration: Bool {
    modifiers == Self.modifierMask(for: keyCode)
  }

  public func matches(keyCode candidateKeyCode: UInt16) -> Bool {
    keyCode == candidateKeyCode
  }

  public func isPressed(eventKeyCode: UInt16, eventModifiers: UInt64) -> Bool {
    matches(keyCode: eventKeyCode)
      && isModifierKey
      && (eventModifiers & modifiers) == modifiers
  }

  public static func modifierMask(for keyCode: UInt16) -> UInt64 {
    switch keyCode {
    case 54, 55: commandMask
    case 56, 60: shiftMask
    case 58, 61: optionMask
    case 59, 62: controlMask
    case 63: functionMask
    default: 0
    }
  }
}
