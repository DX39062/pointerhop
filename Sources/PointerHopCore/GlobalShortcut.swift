import Foundation

public struct GlobalShortcut: Codable, Equatable, Sendable {
  public static let commandMask: UInt64 = 1 << 20
  public static let shiftMask: UInt64 = 1 << 17
  public static let controlMask: UInt64 = 1 << 18
  public static let optionMask: UInt64 = 1 << 19
  public static let functionMask: UInt64 = 1 << 23
  public static let relevantModifierMask =
    commandMask | shiftMask | controlMask | optionMask | functionMask

  public var keyCode: UInt16?
  public var modifiers: UInt64

  public init(keyCode: UInt16?, modifiers: UInt64) {
    self.keyCode = keyCode
    self.modifiers = modifiers & Self.relevantModifierMask
  }

  public var isModifierOnly: Bool { keyCode == nil }

  public func matches(keyCode candidateKeyCode: UInt16, modifiers candidateModifiers: UInt64)
    -> Bool
  {
    guard let keyCode else { return false }
    return keyCode == candidateKeyCode
      && (candidateModifiers & Self.relevantModifierMask) == modifiers
  }

  public func matchesModifiers(_ candidateModifiers: UInt64) -> Bool {
    (candidateModifiers & Self.relevantModifierMask) == modifiers
  }
}
