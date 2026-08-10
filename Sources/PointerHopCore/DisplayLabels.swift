import Foundation

public struct DisplayLabel: Equatable, Sendable {
  public let title: String
  public let keyCode: UInt16

  public init(title: String, keyCode: UInt16) {
    self.title = title
    self.keyCode = keyCode
  }
}

public enum DisplayLabels {
  private static let digits: [(String, UInt16)] = [
    ("1", 18), ("2", 19), ("3", 20), ("4", 21), ("5", 23),
    ("6", 22), ("7", 26), ("8", 28), ("9", 25),
  ]

  private static let letters: [(String, UInt16)] = [
    ("A", 0), ("S", 1), ("D", 2), ("F", 3), ("G", 5),
    ("H", 4), ("J", 38), ("K", 40), ("L", 37), ("Q", 12),
    ("W", 13), ("E", 14), ("R", 15), ("T", 17), ("Y", 16),
    ("U", 32), ("I", 34), ("O", 31), ("P", 35),
  ]

  public static func labels(count: Int, excludingKeyCode: UInt16? = nil) -> [DisplayLabel] {
    guard count > 0 else { return [] }
    let availableDigits = digits.filter { $0.1 != excludingKeyCode }
    let availableLetters = letters.filter { $0.1 != excludingKeyCode }
    let source =
      count <= availableDigits.count ? availableDigits : availableDigits + availableLetters
    return source.prefix(count).map(DisplayLabel.init)
  }
}
