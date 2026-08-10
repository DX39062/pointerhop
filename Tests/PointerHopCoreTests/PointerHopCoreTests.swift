import CoreGraphics
import Foundation
import Testing

@testable import PointerHopCore

@Test func rightOptionMatchesOnePhysicalModifierKey() {
  let trigger = GlobalShortcut.rightOption

  #expect(trigger.isModifierKey)
  #expect(trigger.matches(keyCode: 61))
  #expect(!trigger.matches(keyCode: 58))
  #expect(trigger.isPressed(eventKeyCode: 61, eventModifiers: GlobalShortcut.optionMask))
  #expect(!trigger.isPressed(eventKeyCode: 61, eventModifiers: 0))
}

@Test func ordinaryTriggerIsOneKeyWithoutModifiers() {
  let trigger = GlobalShortcut(keyCode: 49)

  #expect(!trigger.isModifierKey)
  #expect(trigger.isSingleKeyConfiguration)
  #expect(trigger.matches(keyCode: 49))
}

@Test func legacyKeyCombinationIsRejectedAsSingleKeyConfiguration() throws {
  let legacyData = Data(#"{"keyCode":49,"modifiers":786432}"#.utf8)
  let legacyShortcut = try JSONDecoder().decode(GlobalShortcut.self, from: legacyData)

  #expect(!legacyShortcut.isSingleKeyConfiguration)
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
  #expect(DisplayLabels.labels(count: 3, excludingKeyCode: 18).map(\.title) == ["2", "3", "4"])
}
