import SwiftUI
import WatchColorCore

/// Lightweight celebratory confetti burst when a kid finishes coloring a picture.
struct ConfettiView: View {
    let triggerDate: Date

    private struct Piece: Identifiable {
        let id: Int
        let angle: Double
        let speed: Double
        let color: Color
        let size: CGFloat
        let spin: Double
    }

    private let pieces: [Piece] = {
        let colors: [Color] = [
            ColorPalette.red.swiftUIColor,
            ColorPalette.orange.swiftUIColor,
            ColorPalette.yellow.swiftUIColor,
            ColorPalette.lime.swiftUIColor,
            ColorPalette.sky.swiftUIColor,
            ColorPalette.purple.swiftUIColor,
            ColorPalette.pink.swiftUIColor
        ]
        return (0..<26).map { i in
            let fraction = Double(i) / 26.0
            let angle = fraction * .pi * 2.0 + Double((i * 37) % 10) * 0.06
            let speed = 55.0 + Double((i * 29) % 55)
            let size = CGFloat(5 + (i % 4))
            let spin = Double((i % 2 == 0) ? 1 : -1) * (4.0 + Double(i % 5))
            return Piece(
                id: i,
                angle: angle,
                speed: speed,
                color: colors[i % colors.count],
                size: size,
                spin: spin
            )
        }
    }()

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(triggerDate)
            Canvas { context, size in
                guard elapsed >= 0, elapsed < 2.2 else { return }
                let progress = elapsed / 2.2
                let opacity = max(0, 1.0 - progress * progress)
                let origin = CGPoint(x: size.width * 0.5, y: size.height * 0.45)

                for piece in pieces {
                    let dx = cos(piece.angle) * piece.speed * elapsed
                    let dy = sin(piece.angle) * piece.speed * elapsed + 48.0 * elapsed * elapsed
                    let pos = CGPoint(x: origin.x + dx, y: origin.y + dy)
                    let rect = CGRect(
                        x: -piece.size * 0.5,
                        y: -piece.size * 0.35,
                        width: piece.size,
                        height: piece.size * 0.7
                    )
                    var copy = context
                    copy.opacity = opacity
                    copy.translateBy(x: pos.x, y: pos.y)
                    copy.rotate(by: .radians(piece.spin * elapsed))
                    copy.fill(
                        Path(roundedRect: rect, cornerRadius: 1.5),
                        with: .color(piece.color)
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}
