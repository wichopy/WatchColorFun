import CoreGraphics
import Foundation

/// Normalized vector path commands in `[0, 1] x [0, 1]` artwork coordinates.
public enum PathCommand: Sendable, Equatable {
    case move(CGPoint)
    case line(CGPoint)
    case quadCurve(to: CGPoint, control: CGPoint)
    case curve(to: CGPoint, control1: CGPoint, control2: CGPoint)
    case rect(CGRect, cornerRadius: CGFloat)
    case ellipse(CGRect)
    case polygon([CGPoint])
    case star(center: CGPoint, outerRadius: CGFloat, innerRadius: CGFloat, points: Int)
    case rainbowBand(center: CGPoint, outerRadius: CGFloat, innerRadius: CGFloat, startAngle: CGFloat, endAngle: CGFloat)
    case close
}

public extension Array where Element == PathCommand {
    /// Builds a `CGPath` mapped into `rect` (preserving aspect ratio inside `rect`).
    func makeCGPath(in rect: CGRect) -> CGPath {
        let path = CGMutablePath()
        let scale = Swift.min(rect.width, rect.height)
        let originX = rect.midX - scale * 0.5
        let originY = rect.midY - scale * 0.5

        func map(_ p: CGPoint) -> CGPoint {
            CGPoint(x: originX + p.x * scale, y: originY + p.y * scale)
        }

        func mapRect(_ r: CGRect) -> CGRect {
            CGRect(
                x: originX + r.origin.x * scale,
                y: originY + r.origin.y * scale,
                width: r.width * scale,
                height: r.height * scale
            )
        }

        for cmd in self {
            switch cmd {
            case .move(let p):
                path.move(to: map(p))
            case .line(let p):
                path.addLine(to: map(p))
            case .quadCurve(let to, let control):
                path.addQuadCurve(to: map(to), control: map(control))
            case .curve(let to, let c1, let c2):
                path.addCurve(to: map(to), control1: map(c1), control2: map(c2))
            case .rect(let r, let cornerRadius):
                let mapped = mapRect(r)
                let cr = Swift.min(cornerRadius * scale, Swift.min(mapped.width, mapped.height) * 0.5)
                if cr > 0 {
                    path.addRoundedRect(in: mapped, cornerWidth: cr, cornerHeight: cr)
                } else {
                    path.addRect(mapped)
                }
            case .ellipse(let r):
                path.addEllipse(in: mapRect(r))
            case .polygon(let pts):
                guard let first = pts.first else { continue }
                path.move(to: map(first))
                for p in pts.dropFirst() {
                    path.addLine(to: map(p))
                }
                path.closeSubpath()
            case .star(let center, let outerR, let innerR, let points):
                guard points >= 3 else { continue }
                let totalVertices = points * 2
                let startAngle = -CGFloat.pi / 2
                for i in 0..<totalVertices {
                    let r = (i % 2 == 0) ? outerR : innerR
                    let angle = startAngle + CGFloat(i) * (.pi / CGFloat(points))
                    let pt = CGPoint(
                        x: center.x + cos(angle) * r,
                        y: center.y + sin(angle) * r
                    )
                    if i == 0 {
                        path.move(to: map(pt))
                    } else {
                        path.addLine(to: map(pt))
                    }
                }
                path.closeSubpath()
            case .rainbowBand(let center, let outerR, let innerR, let startAngle, let endAngle):
                let segments = 28
                let step = (endAngle - startAngle) / CGFloat(segments)
                for i in 0...segments {
                    let angle = startAngle + step * CGFloat(i)
                    let pt = CGPoint(
                        x: center.x + cos(angle) * outerR,
                        y: center.y + sin(angle) * outerR
                    )
                    if i == 0 {
                        path.move(to: map(pt))
                    } else {
                        path.addLine(to: map(pt))
                    }
                }
                for i in stride(from: segments, through: 0, by: -1) {
                    let angle = startAngle + step * CGFloat(i)
                    let pt = CGPoint(
                        x: center.x + cos(angle) * innerR,
                        y: center.y + sin(angle) * innerR
                    )
                    path.addLine(to: map(pt))
                }
                path.closeSubpath()
            case .close:
                path.closeSubpath()
            }
        }
        return path
    }
}

/// A single fillable region inside a coloring page.
public struct ColorRegion: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let commands: [PathCommand]
    public let suggestedColorId: String

    public init(
        id: String,
        name: String,
        suggestedColorId: String,
        commands: [PathCommand]
    ) {
        self.id = id
        self.name = name
        self.suggestedColorId = suggestedColorId
        self.commands = commands
    }

    public func cgPath(in rect: CGRect) -> CGPath {
        commands.makeCGPath(in: rect)
    }

    public func normalizedBoundingBox() -> CGRect {
        cgPath(in: CGRect(x: 0, y: 0, width: 1, height: 1)).boundingBoxOfPath
    }
}

/// Decorative non-colorable details drawn above filled regions (eyes, smiles, sparkles).
public struct DecorativeDetail: Sendable {
    public enum Style: Sendable {
        case fill(r: Double, g: Double, b: Double)
        case stroke(r: Double, g: Double, b: Double, lineWidth: CGFloat)
    }

    public let style: Style
    public let commands: [PathCommand]

    public init(style: Style, commands: [PathCommand]) {
        self.style = style
        self.commands = commands
    }
}

/// A preset kid-friendly coloring page.
public struct ColoringArtwork: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let emoji: String
    public let backdropRGB: (r: Double, g: Double, b: Double)
    /// Ordered bottom-to-top for rendering; hit-testing checks top-to-bottom.
    public let regions: [ColorRegion]
    public let details: [DecorativeDetail]

    public init(
        id: String,
        title: String,
        emoji: String,
        backdropRGB: (r: Double, g: Double, b: Double),
        regions: [ColorRegion],
        details: [DecorativeDetail]
    ) {
        self.id = id
        self.title = title
        self.emoji = emoji
        self.backdropRGB = backdropRGB
        self.regions = regions
        self.details = details
    }

    /// Returns the topmost region containing `point` in `rect`, or `nil`.
    public func hitTest(point: CGPoint, in rect: CGRect) -> ColorRegion? {
        for region in regions.reversed() {
            let path = region.cgPath(in: rect)
            if path.contains(point) {
                return region
            }
        }
        return nil
    }

    /// Returns the topmost region containing a normalized `[0, 1] x [0, 1]` point.
    public func hitTest(normalizedPoint: CGPoint) -> ColorRegion? {
        hitTest(point: normalizedPoint, in: CGRect(x: 0, y: 0, width: 1, height: 1))
    }
}
