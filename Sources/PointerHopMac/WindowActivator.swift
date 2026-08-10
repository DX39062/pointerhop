import AppKit
import ApplicationServices
import CoreGraphics

@MainActor
final class WindowActivator {
  private struct WindowCandidate {
    let processID: pid_t
    let bounds: CGRect
  }

  func activateTopWindow(on display: DisplayTarget) {
    guard AccessibilityPermission.isGranted else { return }
    guard let candidate = topWindow(on: display.quartzBounds) else { return }

    let application = NSRunningApplication(processIdentifier: candidate.processID)
    application?.activate()
    raiseAccessibilityWindow(processID: candidate.processID, matching: candidate.bounds)
  }

  private func topWindow(on displayBounds: CGRect) -> WindowCandidate? {
    guard
      let rawWindows = CGWindowListCopyWindowInfo(
        [.optionOnScreenOnly, .excludeDesktopElements],
        kCGNullWindowID
      ) as? [[CFString: Any]]
    else { return nil }

    let currentPID = ProcessInfo.processInfo.processIdentifier
    for window in rawWindows {
      guard
        (window[kCGWindowLayer] as? NSNumber)?.intValue == 0,
        let pid = (window[kCGWindowOwnerPID] as? NSNumber)?.int32Value,
        pid != currentPID,
        let boundsValue = window[kCGWindowBounds],
        CFGetTypeID(boundsValue as CFTypeRef) == CFDictionaryGetTypeID(),
        let boundsDictionary = boundsValue as? NSDictionary,
        let bounds = CGRect(dictionaryRepresentation: boundsDictionary),
        bounds.width >= 80,
        bounds.height >= 40
      else { continue }

      let intersection = bounds.intersection(displayBounds)
      guard !intersection.isNull, intersection.width * intersection.height > 1 else { continue }
      return WindowCandidate(processID: pid, bounds: bounds)
    }
    return nil
  }

  private func raiseAccessibilityWindow(processID: pid_t, matching expectedBounds: CGRect) {
    let application = AXUIElementCreateApplication(processID)
    var windowsValue: CFTypeRef?
    guard
      AXUIElementCopyAttributeValue(application, kAXWindowsAttribute as CFString, &windowsValue)
        == .success,
      let windows = windowsValue as? [AXUIElement]
    else { return }

    let bestWindow = windows.min { lhs, rhs in
      distance(from: bounds(of: lhs), to: expectedBounds)
        < distance(from: bounds(of: rhs), to: expectedBounds)
    }
    guard let bestWindow else { return }

    _ = AXUIElementPerformAction(bestWindow, kAXRaiseAction as CFString)
    _ = AXUIElementSetAttributeValue(
      application,
      kAXFocusedWindowAttribute as CFString,
      bestWindow
    )
  }

  private func bounds(of window: AXUIElement) -> CGRect? {
    var positionValue: CFTypeRef?
    var sizeValue: CFTypeRef?
    guard
      AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionValue)
        == .success,
      AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeValue) == .success,
      let positionValue,
      let sizeValue,
      CFGetTypeID(positionValue) == AXValueGetTypeID(),
      CFGetTypeID(sizeValue) == AXValueGetTypeID()
    else { return nil }

    let positionAXValue = unsafeDowncast(positionValue, to: AXValue.self)
    let sizeAXValue = unsafeDowncast(sizeValue, to: AXValue.self)

    var position = CGPoint.zero
    var size = CGSize.zero
    guard
      AXValueGetValue(positionAXValue, .cgPoint, &position),
      AXValueGetValue(sizeAXValue, .cgSize, &size)
    else { return nil }
    return CGRect(origin: position, size: size)
  }

  private func distance(from candidate: CGRect?, to expected: CGRect) -> CGFloat {
    guard let candidate else { return .greatestFiniteMagnitude }
    return abs(candidate.minX - expected.minX)
      + abs(candidate.minY - expected.minY)
      + abs(candidate.width - expected.width)
      + abs(candidate.height - expected.height)
  }
}
