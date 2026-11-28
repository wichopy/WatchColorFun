import CoreGraphics
import Foundation

/// Controls what spinning the Apple Watch Digital Crown ("wheel") does on the canvas.
public enum CrownMode: String, Codable, Sendable, CaseIterable {
    /// Spinning the wheel progressively pours color into the active region and advances automatically.
    case fillRegion
    /// Spinning the wheel cycles through the color palette while the finger paints.
    case selectColor
}

/// Feedback events emitted by `ColoringEngine` so the watch UI can play haptics, sparkles, or confetti.
public enum ColoringEvent: Equatable, Sendable {
    case none
    case regionFilled(regionId: String, swatchId: String, newlyCompletedArtwork: Bool)
    case regionErased(regionId: String)
    case crownPouring(regionId: String, progress: Double)
    case activeRegionChanged(regionId: String)
    case swatchChanged(swatchId: String)
    case undone
    case reset
}

/// Pure-Swift coloring game engine driving both finger touch/drag and Digital Crown fill mechanics.
public struct ColoringEngine: Sendable {
    public let artwork: ColoringArtwork
    public private(set) var regionColors: [String: String]
    public private(set) var selectedSwatchId: String
    public var crownMode: CrownMode
    public private(set) var activeRegionIndex: Int
    /// `0.0...1.0` fill level when pouring paint with the Digital Crown.
    public private(set) var crownFillProgress: Double
    private var undoStack: [[String: String]] = []
    private var lastTouchedRegionInStroke: String?
    private var rainbowStep: Int = 0
    private var crownColorAccumulator: Double = 0

    /// Amount of crown rotation needed to pour a region from 0% to 100% (snappy and kid-friendly).
    public static let crownTurnsPerRegion: Double = 1.0
    /// Amount of crown rotation needed to step to the next color in `.selectColor` mode.
    public static let crownStepPerColor: Double = 0.65

    public init(
        artwork: ColoringArtwork,
        savedColors: [String: String] = [:],
        selectedSwatchId: String = ColorPalette.red.id,
        crownMode: CrownMode = .fillRegion
    ) {
        self.artwork = artwork
        // Keep only valid region IDs for this artwork
        let validIds = Set(artwork.regions.map(\.id))
        self.regionColors = savedColors.filter { validIds.contains($0.key) }
        self.selectedSwatchId = ColorPalette.swatch(for: selectedSwatchId)?.id ?? ColorPalette.red.id
        self.crownMode = crownMode
        self.crownFillProgress = 0
        self.activeRegionIndex = 0
        self.activeRegionIndex = nextUncoloredIndex(startingFrom: 0) ?? 0
    }

    public var selectedSwatch: ColorSwatch {
        ColorPalette.swatch(for: selectedSwatchId) ?? ColorPalette.red
    }

    public var activeRegion: ColorRegion? {
        guard artwork.regions.indices.contains(activeRegionIndex) else { return nil }
        return artwork.regions[activeRegionIndex]
    }

    public var coloredRegionCount: Int {
        regionColors.count
    }

    public var totalRegionCount: Int {
        artwork.regions.count
    }

    public var completionRatio: Double {
        guard totalRegionCount > 0 else { return 0 }
        return Double(coloredRegionCount) / Double(totalRegionCount)
    }

    public var isComplete: Bool {
        totalRegionCount > 0 && coloredRegionCount >= totalRegionCount
    }

    public var canUndo: Bool {
        !undoStack.isEmpty
    }

    public mutating func selectSwatch(_ id: String) -> ColoringEvent {
        guard let swatch = ColorPalette.swatch(for: id) else { return .none }
        guard swatch.id != selectedSwatchId else { return .none }
        selectedSwatchId = swatch.id
        return .swatchChanged(swatchId: swatch.id)
    }

    public mutating func toggleCrownMode() {
        crownMode = (crownMode == .fillRegion) ? .selectColor : .fillRegion
        crownFillProgress = 0
        crownColorAccumulator = 0
    }

    /// Resolves the concrete color ID to paint (handles the Magic Rainbow tool).
    private mutating func resolvedPaintColorId(for swatchId: String) -> String? {
        guard let swatch = ColorPalette.swatch(for: swatchId) else { return nil }
        if swatch.isEraser {
            return nil
        }
        if swatch.isRainbow {
            let chosen = ColorPalette.rainbowSolid(step: rainbowStep)
            rainbowStep += 1
            return chosen.id
        }
        return swatch.id
    }

    /// Preview color shown while pouring with the Digital Crown (doesn't advance rainbowStep yet).
    public var activePourSwatch: ColorSwatch {
        let swatch = selectedSwatch
        if swatch.isRainbow {
            return ColorPalette.rainbowSolid(step: rainbowStep)
        }
        return swatch
    }

    /// Directly fills (or erases) a region by ID.
    @discardableResult
    public mutating func fillRegion(_ regionId: String, using swatchId: String? = nil) -> ColoringEvent {
        guard let regionIndex = artwork.regions.firstIndex(where: { $0.id == regionId }) else {
            return .none
        }

        let targetSwatchId = swatchId ?? selectedSwatchId
        let wasCompleteBefore = isComplete

        if let swatch = ColorPalette.swatch(for: targetSwatchId), swatch.isEraser {
            guard regionColors[regionId] != nil else { return .none }
            pushUndoSnapshot()
            regionColors.removeValue(forKey: regionId)
            activeRegionIndex = regionIndex
            crownFillProgress = 0
            return .regionErased(regionId: regionId)
        }

        guard let concreteColorId = resolvedPaintColorId(for: targetSwatchId) else {
            return .none
        }

        // Skip no-op if already the exact same solid color
        if regionColors[regionId] == concreteColorId {
            activeRegionIndex = nextUncoloredIndex(startingFrom: regionIndex + 1) ?? regionIndex
            crownFillProgress = 0
            return .none
        }

        pushUndoSnapshot()
        regionColors[regionId] = concreteColorId
        crownFillProgress = 0

        // Point the Digital Crown at the next uncolored region automatically
        if let next = nextUncoloredIndex(startingFrom: regionIndex + 1) {
            activeRegionIndex = next
        } else {
            activeRegionIndex = (regionIndex + 1) % max(1, artwork.regions.count)
        }

        let newlyCompleted = !wasCompleteBefore && isComplete
        return .regionFilled(
            regionId: regionId,
            swatchId: concreteColorId,
            newlyCompletedArtwork: newlyCompleted
        )
    }

    /// Handles a finger tap or continuous drag gesture on the coloring canvas.
    @discardableResult
    public mutating func handleTouch(at point: CGPoint, in rect: CGRect, isDrag: Bool) -> ColoringEvent {
        guard let region = artwork.hitTest(point: point, in: rect) else {
            return .none
        }
        if isDrag && lastTouchedRegionInStroke == region.id {
            return .none
        }
        lastTouchedRegionInStroke = region.id
        return fillRegion(region.id)
    }

    public mutating func endTouchStroke() {
        lastTouchedRegionInStroke = nil
    }

    /// Handles incremental Digital Crown ("wheel") rotation.
    /// Positive delta pours forward / advances; negative delta drains or steps back.
    @discardableResult
    public mutating func handleCrownDelta(_ delta: Double) -> ColoringEvent {
        guard abs(delta) > 0.0001 else { return .none }

        switch crownMode {
        case .selectColor:
            crownColorAccumulator += delta
            let steps = Int((crownColorAccumulator / Self.crownStepPerColor).rounded(.towardZero))
            guard steps != 0 else { return .none }
            crownColorAccumulator -= Double(steps) * Self.crownStepPerColor
            let count = ColorPalette.all.count
            let currentIdx = ColorPalette.index(of: selectedSwatchId)
            let nextIdx = ((currentIdx + steps) % count + count) % count
            selectedSwatchId = ColorPalette.all[nextIdx].id
            return .swatchChanged(swatchId: selectedSwatchId)

        case .fillRegion:
            guard !artwork.regions.isEmpty else { return .none }
            let region = artwork.regions[activeRegionIndex]

            if delta > 0 {
                // Pour paint into the active region
                let nextProgress = crownFillProgress + (delta / Self.crownTurnsPerRegion)
                if nextProgress >= 1.0 {
                    // Complete the fill!
                    let event = fillRegion(region.id)
                    if event == .none {
                        // Region already had this color; move to next region smoothly
                        activeRegionIndex = (activeRegionIndex + 1) % artwork.regions.count
                        crownFillProgress = 0
                        return .activeRegionChanged(regionId: artwork.regions[activeRegionIndex].id)
                    }
                    return event
                } else {
                    crownFillProgress = max(0, min(1, nextProgress))
                    return .crownPouring(regionId: region.id, progress: crownFillProgress)
                }
            } else {
                // Spinning backward drains current pour, or steps back to previous region
                let nextProgress = crownFillProgress + (delta / Self.crownTurnsPerRegion)
                if nextProgress < 0 {
                    crownFillProgress = 0
                    let count = artwork.regions.count
                    activeRegionIndex = (activeRegionIndex - 1 + count) % count
                    return .activeRegionChanged(regionId: artwork.regions[activeRegionIndex].id)
                } else {
                    crownFillProgress = nextProgress
                    return .crownPouring(regionId: region.id, progress: crownFillProgress)
                }
            }
        }
    }

    @discardableResult
    public mutating func undo() -> ColoringEvent {
        guard let previous = undoStack.popLast() else { return .none }
        regionColors = previous
        crownFillProgress = 0
        if let next = nextUncoloredIndex(startingFrom: 0) {
            activeRegionIndex = next
        }
        return .undone
    }

    @discardableResult
    public mutating func reset() -> ColoringEvent {
        guard !regionColors.isEmpty else { return .none }
        pushUndoSnapshot()
        regionColors = [:]
        crownFillProgress = 0
        activeRegionIndex = 0
        return .reset
    }

    private mutating func pushUndoSnapshot() {
        undoStack.append(regionColors)
        if undoStack.count > 30 {
            undoStack.removeFirst()
        }
    }

    private func nextUncoloredIndex(startingFrom start: Int) -> Int? {
        let count = artwork.regions.count
        guard count > 0 else { return nil }
        for offset in 0..<count {
            let idx = (start + offset) % count
            let region = artwork.regions[idx]
            if regionColors[region.id] == nil {
                return idx
            }
        }
        return nil
    }
}
