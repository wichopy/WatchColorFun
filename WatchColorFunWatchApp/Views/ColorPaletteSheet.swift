import SwiftUI
import WatchColorCore

/// Big, bubbly kid-friendly color picker supporting both finger taps and Digital Crown scrolling.
struct ColorPaletteSheet: View {
    @Binding var selectedSwatchId: String
    @Environment(\.dismiss) private var dismiss

    @State private var crownIndex: Double = 0
    @FocusState private var isFocused: Bool

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    private var activeSwatch: ColorSwatch {
        ColorPalette.swatch(for: selectedSwatchId) ?? ColorPalette.red
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Text(activeSwatch.isRainbow ? "🌈 Magic Rainbow" : (activeSwatch.isEraser ? "🧽 Eraser" : activeSwatch.name))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(ColorPalette.all) { swatch in
                        let isSelected = swatch.id == selectedSwatchId
                        Button {
                            selectedSwatchId = swatch.id
                            HapticManager.playColorChange()
                            dismiss()
                        } label: {
                            SwatchBubble(swatch: swatch, isSelected: isSelected)
                                .frame(height: 38)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
            }
            .padding(.vertical, 4)
        }
        .focusable(true)
        .focused($isFocused)
        #if os(watchOS)
        .digitalCrownRotation(
            $crownIndex,
            from: 0,
            through: Double(ColorPalette.all.count - 1),
            by: 1,
            sensitivity: .medium,
            isContinuous: true,
            isHapticFeedbackEnabled: true
        )
        #endif
        .onAppear {
            crownIndex = Double(ColorPalette.index(of: selectedSwatchId))
            isFocused = true
        }
        .onChange(of: crownIndex) { _, newValue in
            let idx = max(0, min(ColorPalette.all.count - 1, Int(newValue.rounded())))
            let nextId = ColorPalette.all[idx].id
            if nextId != selectedSwatchId {
                selectedSwatchId = nextId
            }
        }
    }
}

/// Reusable glossy crayon/paint bubble used in both the toolbar and palette sheet.
struct SwatchBubble: View {
    let swatch: ColorSwatch
    let isSelected: Bool

    private static let rainbowGradient = AngularGradient(
        colors: [
            ColorPalette.red.swiftUIColor,
            ColorPalette.orange.swiftUIColor,
            ColorPalette.yellow.swiftUIColor,
            ColorPalette.lime.swiftUIColor,
            ColorPalette.sky.swiftUIColor,
            ColorPalette.purple.swiftUIColor,
            ColorPalette.pink.swiftUIColor,
            ColorPalette.red.swiftUIColor
        ],
        center: .center
    )

    var body: some View {
        ZStack {
            if swatch.isRainbow {
                Circle()
                    .fill(Self.rainbowGradient)
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(radius: 1.5)
            } else if swatch.isEraser {
                Circle()
                    .fill(Color(white: 0.92))
                Image(systemName: "eraser.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.pink)
            } else {
                Circle()
                    .fill(swatch.swiftUIColor)
                // Glossy top shine for toy-like feel
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.45), .clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                    .padding(3)
            }
        }
        .overlay {
            Circle()
                .strokeBorder(
                    isSelected ? Color.white : Color.white.opacity(0.3),
                    lineWidth: isSelected ? 3 : 1.2
                )
        }
        .scaleEffect(isSelected ? 1.07 : 1.0)
        .animation(.spring(response: 0.22, dampingFraction: 0.7), value: isSelected)
    }
}
