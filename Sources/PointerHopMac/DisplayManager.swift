import AppKit
import ColorSync
import CoreGraphics
import PointerHopCore

struct DisplayTarget {
  let displayID: CGDirectDisplayID
  let persistentID: String
  let screen: NSScreen
  let quartzBounds: CGRect
  let label: DisplayLabel
}

@MainActor
final class DisplayManager {
  private(set) var targets: [DisplayTarget] = []

  init() {
    refresh()
  }

  func refresh(excludingSelectionKeyCode: UInt16? = nil) {
    let displays = NSScreen.screens.compactMap {
      screen -> (CGDirectDisplayID, String, NSScreen, CGRect)? in
      guard
        let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
      else { return nil }

      let displayID = CGDirectDisplayID(number.uint32Value)
      guard CGDisplayMirrorsDisplay(displayID) == kCGNullDirectDisplay else { return nil }
      let bounds = CGDisplayBounds(displayID)
      guard bounds.width > 0, bounds.height > 0 else { return nil }
      return (displayID, Self.persistentID(for: displayID), screen, bounds)
    }
    .sorted {
      if abs($0.3.minX - $1.3.minX) > 1 { return $0.3.minX < $1.3.minX }
      return $0.3.minY < $1.3.minY
    }

    let labels = DisplayLabels.labels(
      count: displays.count,
      excludingKeyCode: excludingSelectionKeyCode
    )
    targets = zip(displays, labels).map { display, label in
      DisplayTarget(
        displayID: display.0,
        persistentID: display.1,
        screen: display.2,
        quartzBounds: display.3,
        label: label
      )
    }
  }

  func target(containing point: CGPoint) -> DisplayTarget? {
    targets.first { $0.quartzBounds.contains(point) }
  }

  func target(forSelectionKeyCode keyCode: UInt16) -> DisplayTarget? {
    targets.first { $0.label.keyCode == keyCode }
  }

  private static func persistentID(for displayID: CGDirectDisplayID) -> String {
    guard let unmanagedUUID = CGDisplayCreateUUIDFromDisplayID(displayID) else {
      return "display-\(displayID)"
    }
    let uuid = unmanagedUUID.takeRetainedValue()
    return CFUUIDCreateString(kCFAllocatorDefault, uuid) as String
  }
}
