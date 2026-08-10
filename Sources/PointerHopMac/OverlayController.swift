import AppKit

@MainActor
final class OverlayController {
  private var panels: [NSPanel] = []

  func show(targets: [DisplayTarget]) {
    hide()
    panels = targets.map(makePanel)
    for panel in panels {
      panel.orderFrontRegardless()
    }
  }

  func hide() {
    for panel in panels {
      panel.orderOut(nil)
    }
    panels.removeAll()
  }

  private func makePanel(for target: DisplayTarget) -> NSPanel {
    let panel = NSPanel(
      contentRect: target.screen.frame,
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false,
      screen: target.screen
    )
    panel.backgroundColor = .clear
    panel.isOpaque = false
    panel.hasShadow = false
    panel.ignoresMouseEvents = true
    panel.hidesOnDeactivate = false
    panel.level = .screenSaver
    panel.collectionBehavior = [
      .canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle,
    ]
    panel.contentView = DisplayLabelView(
      label: target.label.title,
      frame: NSRect(origin: .zero, size: target.screen.frame.size)
    )
    return panel
  }
}

private final class DisplayLabelView: NSView {
  private let label: String

  init(label: String, frame: CGRect) {
    self.label = label
    super.init(frame: frame)
    wantsLayer = true
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { nil }

  override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)

    let size = NSSize(width: 118, height: 118)
    let box = NSRect(
      x: bounds.midX - size.width / 2,
      y: bounds.midY - size.height / 2,
      width: size.width,
      height: size.height
    )
    let path = NSBezierPath(roundedRect: box, xRadius: 25, yRadius: 25)
    NSColor.black.withAlphaComponent(0.78).setFill()
    path.fill()
    NSColor.white.withAlphaComponent(0.18).setStroke()
    path.lineWidth = 1
    path.stroke()

    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let attributes: [NSAttributedString.Key: Any] = [
      .font: NSFont.monospacedSystemFont(ofSize: 64, weight: .semibold),
      .foregroundColor: NSColor.white,
      .paragraphStyle: paragraph,
    ]
    let textRect = NSRect(x: box.minX, y: box.midY - 40, width: box.width, height: 80)
    label.draw(in: textRect, withAttributes: attributes)
  }
}
