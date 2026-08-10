import CoreGraphics
import Testing

@testable import PointerHopCore

@Test func shortcutRequiresExactRelevantModifiers() {
  let shortcut = GlobalShortcut(
    keyCode: 49,
    modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask
  )

  #expect(
    shortcut.matches(
      keyCode: 49,
      modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask
    ))
  #expect(
    !shortcut.matches(
      keyCode: 49,
      modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask | GlobalShortcut.shiftMask
    ))
  #expect(
    !shortcut.matches(
      keyCode: 36,
      modifiers: GlobalShortcut.controlMask | GlobalShortcut.optionMask
    ))
}

@Test func geometryRoundTripsAcrossOffsetDisplay() {
  let bounds = CGRect(x: -1920, y: 120, width: 1920, height: 1080)
  let original = CGPoint(x: -480, y: 390)
  let normalized = DisplayGeometry.normalize(original, in: bounds)
  let restored = DisplayGeometry.denormalize(normalized, in: bounds)

  #expect(abs(restored.x - original.x) < 0.001)
  #expect(abs(restored.y - original.y) < 0.001)
}

@Test func geometryClampsOutsidePoints() {
  let bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
  let normalized = DisplayGeometry.normalize(CGPoint(x: -50, y: 150), in: bounds)

  #expect(normalized == NormalizedPoint(x: 0, y: 1))
  #expect(DisplayGeometry.safePoint(CGPoint(x: -1, y: 101), in: bounds) == CGPoint(x: 2, y: 98))
}

@Test func labelsUseDigitsBeforeLetters() {
  #expect(DisplayLabels.labels(count: 3).map(\.title) == ["1", "2", "3"])
  #expect(DisplayLabels.labels(count: 10).last?.title == "A")
}
