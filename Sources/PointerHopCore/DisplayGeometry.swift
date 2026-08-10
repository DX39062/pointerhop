import CoreGraphics

public struct NormalizedPoint: Codable, Equatable, Sendable {
  public var x: Double
  public var y: Double

  public init(x: Double, y: Double) {
    self.x = x
    self.y = y
  }

  public static let center = NormalizedPoint(x: 0.5, y: 0.5)
}

public enum DisplayGeometry {
  public static func normalize(_ point: CGPoint, in bounds: CGRect) -> NormalizedPoint {
    guard bounds.width > 0, bounds.height > 0 else { return .center }
    return NormalizedPoint(
      x: ((point.x - bounds.minX) / bounds.width).clamped(to: 0...1),
      y: ((point.y - bounds.minY) / bounds.height).clamped(to: 0...1)
    )
  }

  public static func denormalize(_ point: NormalizedPoint, in bounds: CGRect) -> CGPoint {
    CGPoint(
      x: bounds.minX + point.x.clamped(to: 0...1) * bounds.width,
      y: bounds.minY + point.y.clamped(to: 0...1) * bounds.height
    )
  }

  public static func safePoint(_ point: CGPoint, in bounds: CGRect, inset: CGFloat = 2) -> CGPoint {
    guard bounds.width > inset * 2, bounds.height > inset * 2 else {
      return CGPoint(x: bounds.midX, y: bounds.midY)
    }
    return CGPoint(
      x: point.x.clamped(to: (bounds.minX + inset)...(bounds.maxX - inset)),
      y: point.y.clamped(to: (bounds.minY + inset)...(bounds.maxY - inset))
    )
  }
}

extension Comparable {
  fileprivate func clamped(to range: ClosedRange<Self>) -> Self {
    min(max(self, range.lowerBound), range.upperBound)
  }
}
