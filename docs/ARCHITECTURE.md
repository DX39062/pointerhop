# Architecture

PointerHop is split into a portable core and a small native macOS shell.

## Event flow

```text
CGEventTap
  ├─ pointer movement ──> PointerHistory
  └─ keyboard events ──> TriggerStateMachine
                            ├─ hold trigger key ─> OverlayController
                            ├─ select label ──> CGWarpMouseCursorPosition
                            └─ cancel ────────> hide overlays

DisplayManager ──> display UUID, geometry, order, and labels
WindowActivator ─> visible CGWindow candidate + Accessibility focus
SettingsStore ───> trigger key and normalized pointer history
```

## PointerHopCore

`PointerHopCore` contains behavior that does not depend on AppKit:

- exact physical trigger-key matching, including left/right modifiers;
- display label assignment;
- normalized coordinate conversion and bounds safety.

This boundary is intentionally small so a future Windows or Linux implementation can reuse product rules without emulating AppKit types.

## PointerHopMac

The macOS executable owns all privileged and platform-specific behavior:

- `GlobalEventTap` installs a session event tap and automatically re-enables it after timeout or user-input disablement.
- `DisplayManager` rebuilds display snapshots after screen parameter changes and ignores mirrored secondaries.
- `OverlayController` creates transparent, non-activating panels that participate in full-screen Spaces.
- `PointerHistory` stores normalized positions by stable display UUID and batches UserDefaults writes.
- `WindowActivator` finds the first normal, on-screen window intersecting the destination and raises the matching Accessibility window.
- `SettingsWindowController` records one trigger key and manages Accessibility and launch-at-login state.
- `L10n` loads Simplified Chinese strings from the application bundle and keeps Chinese fallback values for direct SwiftPM execution.

## Trigger state machine

The state machine has three states:

- `idle`
- `waitingForModifierHold`
- `selecting`

Every trigger key must be held for 150 ms before showing overlays. The trigger key, selection keys, and their matching release events are consumed so they are not delivered to the previously focused application. If the chosen trigger overlaps a display-selection label, that label is skipped.

## Display and Space behavior

- Displays are ordered spatially from left to right, then top to bottom.
- The first nine destinations use physical number-row keys; additional destinations use letters.
- A disconnected display keeps its stored normalized pointer location.
- PointerHop only considers windows already visible in the current Spaces. It does not intentionally switch Spaces.
- Mirrored secondaries are not separate destinations.

## Security and privacy

PointerHop is intentionally not App Sandbox enabled because global event taps and cross-application Accessibility control are core product behavior. It does not use networking or persist window contents, titles, keystrokes, or application activity.
