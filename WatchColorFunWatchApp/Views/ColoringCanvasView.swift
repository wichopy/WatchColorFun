import SwiftUI
import WatchColorCore

/// Interactive Apple Watch coloring screen supporting both finger tap/drag AND Digital Crown wheel filling!
struct ColoringCanvasView: View {
    let artwork: ColoringArtwork
    let appModel: AppViewModel

    @State private var engine: ColoringEngine
    @State private var crownValue: Double = 0
    @State private var isDraggingStroke: Bool = false
    @State private var showingPalette: Bool = false
    @State private var showingResetConfirm: Bool = false

    @State private var celebrationDate: Date?
    @State private var toastText: String?
    @State private var toastDismissTask: Task<Void, Never>?

    @State private var sparkleBurst: SparkleBurst?
    @FocusState private var isCanvasFocused: Bool

    fileprivate struct SparkleBurst: Identifiable {
        let id = UUID()
        let normalizedCenter: CGPoint
        let color: Color
        let createdAt: Date
    }

    init(artwork: ColoringArtwork, appModel: AppViewModel) {
        self.artwork = artwork
        self.appModel = appModel
        _engine = State(
            initialValue: ColoringEngine(
                artwork: artwork,
                savedColors: appModel.colors(for: artwork.id),
                selectedSwatchId: ColorPalette.red.id,
                crownMode: .fillRegion
            )
        )
    }

    var body: some View {
        VStack(spacing: 4) {
            // Main square coloring canvas (fills all available space cleanly)
            ZStack {
                coloringCanvas
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        if let burst = sparkleBurst {
                            SparklePopOverlay(burst: burst)
                        }
                    }

                if let celebrationDate {
                    ConfettiView(triggerDate: celebrationDate)
                }

                // Temporary cheerful toast banner (color name, mode hint, or completion cheer)
                if let toastText {
                    VStack {
                        Text(toastText)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(.black.opacity(0.75)))
                            .transition(.scale.combined(with: .opacity))
                        Spacer()
                    }
                    .padding(.top, 4)
                    .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Compact, kid-friendly bottom control strip
            controlBar
        }
        .padding(.horizontal, 3)
        .padding(.bottom, 2)
        .navigationTitle("\(artwork.emoji) \(engine.coloredRegionCount)/\(engine.totalRegionCount)")
        #if os(watchOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .focusable(true)
        .focused($isCanvasFocused)
        #if os(watchOS)
        .digitalCrownRotation(
            $crownValue,
            from: -10000,
            through: 10000,
            by: 0.05,
            sensitivity: .medium,
            isContinuous: true,
            isHapticFeedbackEnabled: false
        )
        #endif
        .onAppear {
            isCanvasFocused = true
        }
        .onChange(of: crownValue) { oldValue, newValue in
            guard !showingPalette else { return }
            let delta = newValue - oldValue
            let event = engine.handleCrownDelta(delta)
            handle(event: event)
        }
        .sheet(isPresented: $showingPalette, onDismiss: {
            isCanvasFocused = true
        }) {
            ColorPaletteSheet(
                selectedSwatchId: Binding(
                    get: { engine.selectedSwatchId },
                    set: { newId in
                        let event = engine.selectSwatch(newId)
                        handle(event: event)
                    }
                )
            )
        }
        .confirmationDialog("Start Over?", isPresented: $showingResetConfirm, titleVisibility: .visible) {
            Button("Clear Picture", role: .destructive) {
                let event = engine.reset()
                handle(event: event)
                isCanvasFocused = true
            }
            Button("Keep Coloring", role: .cancel) {
                isCanvasFocused = true
            }
        }
    }

    // MARK: - Interactive Canvas

    private var coloringCanvas: some View {
        GeometryReader { geo in
            let animateHighlight = (engine.crownMode == .fillRegion && !showingPalette)
            TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: !animateHighlight)) { timeline in
                let pulse = timeline.date.timeIntervalSinceReferenceDate * 4.2
                Canvas { context, size in
                    ArtworkCanvasRenderer.draw(
                        artwork: artwork,
                        regionColors: engine.regionColors,
                        in: context,
                        size: size,
                        activeRegionId: engine.activeRegion?.id,
                        crownFillProgress: engine.crownFillProgress,
                        pourSwatch: engine.activePourSwatch,
                        highlightPulse: pulse,
                        showHighlight: engine.crownMode == .fillRegion
                    )
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let rect = CGRect(origin: .zero, size: geo.size)
                        let event = engine.handleTouch(
                            at: value.location,
                            in: rect,
                            isDrag: isDraggingStroke
                        )
                        isDraggingStroke = true
                        handle(event: event)
                    }
                    .onEnded { _ in
                        isDraggingStroke = false
                        engine.endTouchStroke()
                    }
            )
        }
    }

    // MARK: - Kid-Friendly Bottom Control Bar

    private var controlBar: some View {
        HStack(spacing: 6) {
            // 1. Active Color Swatch (opens big bubbly palette)
            Button {
                showingPalette = true
            } label: {
                SwatchBubble(swatch: engine.selectedSwatch, isSelected: true)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Pick Color")

            // 2. Digital Crown ("Wheel") Mode Toggle: Pour Fill vs. Color Wheel
            Button {
                engine.toggleCrownMode()
                HapticManager.playColorChange()
                let label = (engine.crownMode == .fillRegion) ? "🎡 Wheel: Fill!" : "🎨 Wheel: Colors!"
                showToast(label)
                isCanvasFocused = true
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: engine.crownMode == .fillRegion ? "drop.fill" : "paintpalette.fill")
                        .font(.system(size: 12, weight: .bold))
                    Text(engine.crownMode == .fillRegion ? "Fill" : "Color")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 8)
                .frame(height: 28)
                .background(
                    Capsule().fill(
                        engine.crownMode == .fillRegion
                            ? Color.yellow
                            : Color.cyan
                    )
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle Wheel Mode")

            Spacer(minLength: 0)

            // 3. Undo
            Button {
                let event = engine.undo()
                handle(event: event)
                isCanvasFocused = true
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(engine.canUndo ? .white : .white.opacity(0.3))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(.white.opacity(0.16)))
            }
            .buttonStyle(.plain)
            .disabled(!engine.canUndo)
            .accessibilityLabel("Undo")

            // 4. Reset
            Button {
                showingResetConfirm = true
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(engine.coloredRegionCount > 0 ? .white : .white.opacity(0.3))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(.white.opacity(0.16)))
            }
            .buttonStyle(.plain)
            .disabled(engine.coloredRegionCount == 0)
            .accessibilityLabel("Start Over")
        }
        .frame(height: 32)
    }

    // MARK: - Event Handling & Feedback

    private func handle(event: ColoringEvent) {
        switch event {
        case .none:
            break

        case .regionFilled(let regionId, let swatchId, let newlyCompleted):
            appModel.save(colors: engine.regionColors, for: artwork.id)
            triggerSparkle(for: regionId, swatchId: swatchId)

            if newlyCompleted {
                HapticManager.playCelebrate()
                celebrationDate = Date()
                showToast("⭐ Awesome Job! ⭐", duration: 2.2)
            } else {
                HapticManager.playFill()
            }

        case .regionErased:
            appModel.save(colors: engine.regionColors, for: artwork.id)
            HapticManager.playErase()

        case .crownPouring:
            HapticManager.playPourTick()

        case .activeRegionChanged:
            HapticManager.playColorChange()

        case .swatchChanged(let swatchId):
            HapticManager.playColorChange()
            if let swatch = ColorPalette.swatch(for: swatchId) {
                let text = swatch.isRainbow ? "🌈 Magic!" : (swatch.isEraser ? "🧽 Eraser" : swatch.name)
                showToast(text, duration: 1.0)
            }

        case .undone:
            appModel.save(colors: engine.regionColors, for: artwork.id)
            HapticManager.playErase()

        case .reset:
            appModel.save(colors: engine.regionColors, for: artwork.id)
            celebrationDate = nil
            HapticManager.playErase()
            showToast("Fresh Page ✨", duration: 1.1)
        }
    }

    private func triggerSparkle(for regionId: String, swatchId: String) {
        guard let region = artwork.regions.first(where: { $0.id == regionId }) else { return }
        let box = region.normalizedBoundingBox()
        let center = CGPoint(x: box.midX, y: box.midY)
        let color = ColorPalette.swatch(for: swatchId)?.swiftUIColor ?? .yellow
        sparkleBurst = SparkleBurst(normalizedCenter: center, color: color, createdAt: Date())
    }

    private func showToast(_ text: String, duration: TimeInterval = 1.2) {
        toastDismissTask?.cancel()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            toastText = text
        }
        toastDismissTask = Task {
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                toastText = nil
            }
        }
    }
}

/// Cute radiating star burst right over a freshly colored region.
private struct SparklePopOverlay: View {
    let burst: ColoringCanvasView.SparkleBurst

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(burst.createdAt)
            Canvas { context, size in
                guard elapsed >= 0, elapsed < 0.45 else { return }
                let progress = elapsed / 0.45
                let scale = min(size.width, size.height)
                let originX = (size.width - scale) * 0.5 + burst.normalizedCenter.x * scale
                let originY = (size.height - scale) * 0.5 + burst.normalizedCenter.y * scale
                let radius = scale * 0.14 * CGFloat(progress)
                let opacity = max(0, 1.0 - progress)

                for i in 0..<6 {
                    let angle = (Double(i) / 6.0) * .pi * 2.0 + 0.3
                    let px = originX + CGFloat(cos(angle)) * radius
                    let py = originY + CGFloat(sin(angle)) * radius
                    let dotSize = max(2, scale * 0.032 * CGFloat(1.0 - progress * 0.5))
                    let dotRect = CGRect(
                        x: px - dotSize * 0.5,
                        y: py - dotSize * 0.5,
                        width: dotSize,
                        height: dotSize
                    )
                    context.fill(
                        Path(ellipseIn: dotRect),
                        with: .color(Color.white.opacity(opacity))
                    )
                    context.stroke(
                        Path(ellipseIn: dotRect),
                        with: .color(burst.color.opacity(opacity)),
                        lineWidth: 1.2
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}
