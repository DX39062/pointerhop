import AppKit
import CoreGraphics
import PointerHopCore

@MainActor
final class AppController: NSObject, NSMenuDelegate {
  private enum TriggerState {
    case idle
    case waitingForHold(GlobalShortcut)
    case selecting(GlobalShortcut)
  }

  private let settings = SettingsStore()
  private lazy var pointerHistory = PointerHistory(settings: settings)
  private let displays = DisplayManager()
  private let overlays = OverlayController()
  private let windowActivator = WindowActivator()
  private var settingsWindow: SettingsWindowController?

  private var eventTap: GlobalEventTap?
  private var statusItem: NSStatusItem?
  private var permissionItem: NSMenuItem?
  private var shortcutItem: NSMenuItem?
  private var permissionTimer: Timer?
  private var holdWorkItem: DispatchWorkItem?
  private var state: TriggerState = .idle
  private var suppressedKeyUps: Set<UInt16> = []
  private var observers: [NSObjectProtocol] = []

  func start() {
    configureStatusItem()
    observeSystemChanges()
    refreshPermission(requestIfNeeded: true)
  }

  func stop() {
    cancelSelection()
    eventTap?.stop()
    eventTap = nil
    pointerHistory.flush()
    permissionTimer?.invalidate()
    observers.forEach(NotificationCenter.default.removeObserver)
    observers.removeAll()
  }

  func menuWillOpen(_ menu: NSMenu) {
    updateMenuState()
  }

  private func configureStatusItem() {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    if let button = statusItem.button {
      button.image =
        NSImage(
          systemSymbolName: "cursorarrow.motionlines",
          accessibilityDescription: L10n.appAccessibilityDescription
        )
        ?? NSImage(
          systemSymbolName: "cursorarrow",
          accessibilityDescription: L10n.appAccessibilityDescription
        )
    }

    let menu = NSMenu()
    menu.delegate = self
    let shortcutItem = NSMenuItem(title: L10n.menuTriggerKey, action: nil, keyEquivalent: "")
    shortcutItem.isEnabled = false
    menu.addItem(shortcutItem)
    menu.addItem(
      NSMenuItem(title: L10n.menuSettings, action: #selector(showSettings), keyEquivalent: ","))
    menu.addItem(.separator())
    let permissionItem = NSMenuItem(
      title: "", action: #selector(requestPermission), keyEquivalent: "")
    permissionItem.target = self
    menu.addItem(permissionItem)
    menu.addItem(.separator())
    let quitItem = NSMenuItem(title: L10n.menuQuit, action: #selector(quit), keyEquivalent: "q")
    quitItem.target = self
    menu.addItem(quitItem)

    statusItem.menu = menu
    self.statusItem = statusItem
    self.permissionItem = permissionItem
    self.shortcutItem = shortcutItem
    updateMenuState()
  }

  private func observeSystemChanges() {
    let center = NotificationCenter.default
    observers.append(
      center.addObserver(
        forName: NSApplication.didChangeScreenParametersNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        MainActor.assumeIsolated {
          self?.displays.refresh()
          self?.cancelSelection()
        }
      })
    observers.append(
      center.addObserver(
        forName: SettingsStore.shortcutDidChange,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        MainActor.assumeIsolated {
          self?.cancelSelection()
          self?.updateMenuState()
        }
      })
    observers.append(
      center.addObserver(
        forName: ShortcutRecorderControl.recordingDidBegin,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        MainActor.assumeIsolated {
          self?.eventTap?.stop()
        }
      })
    observers.append(
      center.addObserver(
        forName: ShortcutRecorderControl.recordingDidEnd,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        MainActor.assumeIsolated {
          _ = self?.eventTap?.start()
        }
      })
  }

  private func refreshPermission(requestIfNeeded: Bool) {
    if AccessibilityPermission.isGranted {
      permissionTimer?.invalidate()
      permissionTimer = nil
      if eventTap == nil {
        let tap = GlobalEventTap { [weak self] type, event in
          self?.handle(type: type, event: event) ?? false
        }
        if tap.start() {
          eventTap = tap
        }
      }
    } else {
      eventTap?.stop()
      eventTap = nil
      if requestIfNeeded {
        AccessibilityPermission.request()
      }
      if permissionTimer == nil {
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {
          [weak self] _ in
          MainActor.assumeIsolated {
            self?.refreshPermission(requestIfNeeded: false)
          }
        }
      }
    }
    updateMenuState()
    settingsWindow?.refresh()
  }

  private func handle(type: CGEventType, event: CGEvent) -> Bool {
    switch type {
    case .mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged:
      pointerHistory.observe(point: event.location, displays: displays)
      return false

    case .flagsChanged:
      return handleFlagsChanged(event)

    case .keyDown:
      return handleKeyDown(event)

    case .keyUp:
      return handleKeyUp(event)

    default:
      return false
    }
  }

  private func handleFlagsChanged(_ event: CGEvent) -> Bool {
    let shortcut = settings.shortcut
    guard shortcut.isModifierKey else { return false }

    let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
    guard shortcut.matches(keyCode: keyCode) else { return false }
    let isPressed = shortcut.isPressed(
      eventKeyCode: keyCode,
      eventModifiers: event.flags.rawValue
    )

    switch state {
    case .idle where isPressed:
      scheduleHold(shortcut)

    case .waitingForHold where !isPressed:
      cancelHold()

    case .selecting where !isPressed:
      cancelSelection()

    default:
      break
    }
    return true
  }

  private func handleKeyDown(_ event: CGEvent) -> Bool {
    let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
    let shortcut = settings.shortcut

    if !shortcut.isModifierKey && shortcut.matches(keyCode: keyCode) {
      if case .idle = state {
        scheduleHold(shortcut)
      }
      return true
    }

    switch state {
    case .selecting:
      if keyCode == 53 {
        suppressedKeyUps.insert(keyCode)
        cancelSelection()
        return true
      }
      if let target = displays.target(forSelectionKeyCode: keyCode) {
        suppressedKeyUps.insert(keyCode)
        select(target)
        return true
      }

      suppressedKeyUps.insert(keyCode)
      return true

    case .idle, .waitingForHold:
      break
    }
    return false
  }

  private func handleKeyUp(_ event: CGEvent) -> Bool {
    let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
    if suppressedKeyUps.remove(keyCode) != nil { return true }

    let shortcut = settings.shortcut
    if !shortcut.isModifierKey && shortcut.matches(keyCode: keyCode) {
      switch state {
      case .waitingForHold:
        cancelHold()
      case .selecting:
        cancelSelection()
      case .idle:
        break
      }
      return true
    }
    return false
  }

  private func scheduleHold(_ shortcut: GlobalShortcut) {
    cancelHold()
    state = .waitingForHold(shortcut)
    let work = DispatchWorkItem { [weak self] in
      guard let self else { return }
      MainActor.assumeIsolated {
        guard case .waitingForHold(let pending) = self.state,
          pending == shortcut
        else { return }
        self.beginSelection(shortcut)
      }
    }
    holdWorkItem = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: work)
  }

  private func cancelHold() {
    holdWorkItem?.cancel()
    holdWorkItem = nil
    if case .waitingForHold = state { state = .idle }
  }

  private func beginSelection(_ shortcut: GlobalShortcut) {
    holdWorkItem?.cancel()
    holdWorkItem = nil
    displays.refresh(excludingSelectionKeyCode: shortcut.keyCode)
    guard displays.targets.count > 1 else {
      state = .idle
      NSSound.beep()
      return
    }
    state = .selecting(shortcut)
    overlays.show(targets: displays.targets)
  }

  private func select(_ target: DisplayTarget) {
    if let currentLocation = CGEvent(source: nil)?.location {
      pointerHistory.observe(point: currentLocation, displays: displays)
    }
    let destination = pointerHistory.destination(for: target)
    overlays.hide()
    state = .idle

    guard CGWarpMouseCursorPosition(destination) == .success else {
      NSSound.beep()
      return
    }
    pointerHistory.observe(point: destination, displays: displays)
    windowActivator.activateTopWindow(on: target)
  }

  private func cancelSelection() {
    cancelHold()
    overlays.hide()
    state = .idle
  }

  private func updateMenuState() {
    shortcutItem?.title = L10n.menuHold(keyName: ShortcutFormatter.string(for: settings.shortcut))
    if AccessibilityPermission.isGranted {
      permissionItem?.title = L10n.menuAccessibilityGranted
      permissionItem?.isEnabled = false
    } else {
      permissionItem?.title = L10n.menuGrantAccessibility
      permissionItem?.isEnabled = true
    }
  }

  @objc private func showSettings() {
    if settingsWindow == nil {
      settingsWindow = SettingsWindowController(settings: settings)
    }
    settingsWindow?.showWindow(nil)
  }

  @objc private func requestPermission() {
    AccessibilityPermission.request()
    refreshPermission(requestIfNeeded: false)
  }

  @objc private func quit() {
    NSApplication.shared.terminate(nil)
  }
}
