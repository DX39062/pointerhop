import CoreGraphics
import PointerHopCore

@MainActor
final class PointerHistory {
  private let settings: SettingsStore
  private var points: [String: NormalizedPoint]
  private var pendingSave: DispatchWorkItem?

  init(settings: SettingsStore) {
    self.settings = settings
    points = settings.pointerHistory
  }

  func observe(point: CGPoint, displays: DisplayManager) {
    guard let display = displays.target(containing: point) else { return }
    points[display.persistentID] = DisplayGeometry.normalize(point, in: display.quartzBounds)
    scheduleSave()
  }

  func destination(for display: DisplayTarget) -> CGPoint {
    let normalized = points[display.persistentID] ?? .center
    let point = DisplayGeometry.denormalize(normalized, in: display.quartzBounds)
    return DisplayGeometry.safePoint(point, in: display.quartzBounds)
  }

  func flush() {
    pendingSave?.cancel()
    pendingSave = nil
    settings.pointerHistory = points
  }

  private func scheduleSave() {
    guard pendingSave == nil else { return }
    let work = DispatchWorkItem { [weak self] in
      guard let self else { return }
      MainActor.assumeIsolated {
        self.settings.pointerHistory = self.points
        self.pendingSave = nil
      }
    }
    pendingSave = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
  }
}
