import SwiftUI
import WatchColorCore

extension ColorSwatch {
    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue)
    }
}

/// Shared vector drawing renderer used by both the interactive coloring canvas and gallery thumbnails.
enum ArtworkCanvasRenderer {
    static let paperColor = Color(red: 0.99, green: 0.99, blue: 0.98)
    static let outlineColor = Color(red: 0.13, green: 0.15, blue: 0.22)

    static func draw(
        artwork: ColoringArtwork,
        regionColors: [String: String],
        in context: GraphicsContext,
        size: CGSize,
        activeRegionId: String? = nil,
        crownFillProgress: Double = 0,
        pourSwatch: ColorSwatch? = nil,
        highlightPulse: Double = 0,
        showHighlight: Bool = false
    ) {
        let rect = CGRect(origin: .zero, size: size)
        let scale = min(size.width, size.height)
        let outlineWidth = max(1.4, scale * 0.022)

        // 1. Soft pastel paper background
        let backdrop = Color(
            red: artwork.backdropRGB.r,
            green: artwork.backdropRGB.g,
            blue: artwork.backdropRGB.b
        )
        let bgPath = Path(roundedRect: rect, cornerRadius: scale * 0.12)
        context.fill(bgPath, with: .color(backdrop))

        // 2. Draw all fillable regions in bottom-to-top z-order
        for region in artwork.regions {
            let cgPath = region.cgPath(in: rect)
            let path = Path(cgPath)

            // Base fill (colored swatch or clean white coloring paper)
            if let colorId = regionColors[region.id],
               let swatch = ColorPalette.swatch(for: colorId) {
                context.fill(path, with: .color(swatch.swiftUIColor))
            } else {
                context.fill(path, with: .color(paperColor))
            }

            // Smooth rising paint wave when filling this region with the Digital Crown
            if region.id == activeRegionId, crownFillProgress > 0.01, let pour = pourSwatch {
                let bounds = cgPath.boundingBoxOfPath
                let fillHeight = bounds.height * CGFloat(crownFillProgress)
                let waterY = bounds.maxY - fillHeight

                context.drawLayer { layer in
                    layer.clip(to: path)
                    let wavePath = makeLiquidWavePath(
                        in: bounds,
                        waterY: waterY,
                        phase: crownFillProgress * .pi * 5,
                        amplitude: max(2.0, bounds.height * 0.045)
                    )
                    let fillColor = pour.isEraser ? paperColor : pour.swiftUIColor
                    layer.fill(wavePath, with: .color(fillColor.opacity(0.95)))
                }
            }

            // Bold, friendly cartoon outline
            context.stroke(
                path,
                with: .color(outlineColor),
                style: StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round)
            )
        }

        // 3. Draw cute non-colorable details (eyes, smiles, sparkles, waffle lines) on top
        for detail in artwork.details {
            let path = Path(detail.commands.makeCGPath(in: rect))
            switch detail.style {
            case .fill(let r, let g, let b):
                context.fill(path, with: .color(Color(red: r, green: g, blue: b)))
            case .stroke(let r, let g, let b, let normalizedWidth):
                context.stroke(
                    path,
                    with: .color(Color(red: r, green: g, blue: b)),
                    style: StrokeStyle(
                        lineWidth: max(1.0, normalizedWidth * scale),
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            }
        }

        // 4. Pulsing outline on the active Digital Crown target region so kids know what the wheel fills next
        if showHighlight,
           let activeId = activeRegionId,
           let activeRegion = artwork.regions.first(where: { $0.id == activeId }) {
            let path = Path(activeRegion.cgPath(in: rect))
            let ringColor = (pourSwatch?.isEraser == true) ? Color.orange : (pourSwatch?.swiftUIColor ?? Color.yellow)
            let glowOpacity = 0.55 + 0.45 * sin(highlightPulse)
            context.stroke(
                path,
                with: .color(ringColor.opacity(glowOpacity)),
                style: StrokeStyle(
                    lineWidth: max(2.2, scale * 0.032),
                    lineCap: .round,
                    lineJoin: .round,
                    dash: [max(4, scale * 0.05), max(3, scale * 0.035)]
                )
            )
        }
    }

    private static func makeLiquidWavePath(
        in bounds: CGRect,
        waterY: CGFloat,
        phase: Double,
        amplitude: CGFloat
    ) -> Path {
        var path = Path()
        let steps = 16
        let startX = bounds.minX - 2
        let endX = bounds.maxX + 2
        let width = max(1, endX - startX)

        path.move(to: CGPoint(x: startX, y: bounds.maxY + 2))
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = startX + width * t
            let waveOffset = sin(Double(t) * .pi * 2.0 + phase) * Double(amplitude)
            let y = waterY + CGFloat(waveOffset)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: endX, y: bounds.maxY + 2))
        path.closeSubpath()
        return path
    }
}

/// Live preview thumbnail rendered for the Gallery grid.
struct ArtworkThumbnailView: View {
    let artwork: ColoringArtwork
    let regionColors: [String: String]

    var body: some View {
        Canvas { context, size in
            ArtworkCanvasRenderer.draw(
                artwork: artwork,
                regionColors: regionColors,
                in: context,
                size: size
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
