@preconcurrency import CoreGraphics

private let pointerHopEventTapCallback: CGEventTapCallBack = { _, type, event, userInfo in
  guard let userInfo else { return Unmanaged.passUnretained(event) }
  let controller = Unmanaged<GlobalEventTap>.fromOpaque(userInfo).takeUnretainedValue()

  if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
    MainActor.assumeIsolated { controller.enable() }
    return Unmanaged.passUnretained(event)
  }

  return MainActor.assumeIsolated {
    controller.handle(type: type, event: event) ? nil : Unmanaged.passUnretained(event)
  }
}

@MainActor
final class GlobalEventTap {
  typealias Handler = (CGEventType, CGEvent) -> Bool

  private let handler: Handler
  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?

  init(handler: @escaping Handler) {
    self.handler = handler
  }

  @discardableResult
  func start() -> Bool {
    stop()

    let types: [CGEventType] = [
      .keyDown, .keyUp, .flagsChanged,
      .mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged,
    ]
    let mask = types.reduce(CGEventMask(0)) { result, type in
      result | (CGEventMask(1) << type.rawValue)
    }

    guard
      let tap = CGEvent.tapCreate(
        tap: .cgSessionEventTap,
        place: .headInsertEventTap,
        options: .defaultTap,
        eventsOfInterest: mask,
        callback: pointerHopEventTapCallback,
        userInfo: Unmanaged.passUnretained(self).toOpaque()
      )
    else {
      return false
    }

    let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    eventTap = tap
    runLoopSource = source
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    return true
  }

  func stop() {
    if let runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
    }
    if let eventTap {
      CFMachPortInvalidate(eventTap)
    }
    runLoopSource = nil
    eventTap = nil
  }

  func enable() {
    if let eventTap {
      CGEvent.tapEnable(tap: eventTap, enable: true)
    }
  }

  fileprivate func handle(type: CGEventType, event: CGEvent) -> Bool {
    handler(type, event)
  }
}
