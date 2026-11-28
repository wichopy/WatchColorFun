import CoreGraphics
import Foundation
import Testing
@testable import WatchColorCore

@Suite("WatchColorCore Tests")
struct WatchColorCoreTests {

    @Test("All 8 artworks have valid bounds, valid colors, and every region is tappable")
    func allArtworksHaveValidRegionsAndBounds() {
        #expect(ArtworkCatalog.all.count == 8)
        let ids = Set(ArtworkCatalog.all.map(\.id))
        #expect(ids.count == ArtworkCatalog.all.count)

        let unitRect = CGRect(x: 0, y: 0, width: 1, height: 1)

        for artwork in ArtworkCatalog.all {
            #expect(artwork.regions.count >= 6, "\(artwork.title) should have at least 6 regions")
            let regionIds = Set(artwork.regions.map(\.id))
            #expect(regionIds.count == artwork.regions.count, "Duplicate region ID in \(artwork.title)")

            for region in artwork.regions {
                #expect(
                    ColorPalette.swatch(for: region.suggestedColorId) != nil,
                    "Invalid suggestedColorId \(region.suggestedColorId) on \(region.id)"
                )
                let box = region.normalizedBoundingBox()
                #expect(!(box.isNull || box.isEmpty), "Region \(region.id) has empty path")
                #expect(
                    unitRect.insetBy(dx: -0.02, dy: -0.02).contains(box),
                    "Region \(region.id) in \(artwork.title) exceeds bounds: \(box)"
                )

                // Verify every single region has visible, tappable pixels not hidden behind regions above it
                var foundHittablePoint = false
                let steps = 16
                for gx in 1..<steps where !foundHittablePoint {
                    for gy in 1..<steps where !foundHittablePoint {
                        let px = box.minX + box.width * (CGFloat(gx) / CGFloat(steps))
                        let py = box.minY + box.height * (CGFloat(gy) / CGFloat(steps))
                        if artwork.hitTest(normalizedPoint: CGPoint(x: px, y: py))?.id == region.id {
                            foundHittablePoint = true
                        }
                    }
                }
                #expect(
                    foundHittablePoint,
                    "Region \(region.id) in \(artwork.title) is completely covered or unhittable"
                )
            }
        }
    }

    @Test("Finger tap and drag deduplicates repeated hits within one stroke")
    func fingerTapAndDragDeduplication() {
        let artwork = ArtworkCatalog.magicCastle
        var engine = ColoringEngine(artwork: artwork, selectedSwatchId: ColorPalette.purple.id)
        let canvas = CGRect(x: 0, y: 0, width: 200, height: 200)

        // Tap castle gate at center bottom (0.50, 0.78) -> (100, 156)
        let first = engine.handleTouch(at: CGPoint(x: 100, y: 156), in: canvas, isDrag: false)
        #expect(first == .regionFilled(regionId: "castle_gate", swatchId: "purple", newlyCompletedArtwork: false))

        // Continuing drag on the same region does not re-emit or add duplicate undo entries
        let repeated = engine.handleTouch(at: CGPoint(x: 102, y: 158), in: canvas, isDrag: true)
        #expect(repeated == .none)

        // Dragging upward onto the castle wall (0.50, 0.50) -> (100, 100) fills the wall immediately
        let wallHit = engine.handleTouch(at: CGPoint(x: 100, y: 100), in: canvas, isDrag: true)
        #expect(wallHit == .regionFilled(regionId: "castle_wall", swatchId: "purple", newlyCompletedArtwork: false))

        engine.endTouchStroke()
        #expect(engine.coloredRegionCount == 2)
    }

    @Test("Digital Crown pours paint, commits regions, and detects artwork completion")
    func digitalCrownPourFillsAndAdvancesToCompletion() {
        let artwork = ArtworkCatalog.iceCreamCone
        var engine = ColoringEngine(
            artwork: artwork,
            selectedSwatchId: ColorPalette.rainbow.id,
            crownMode: .fillRegion
        )

        // Pour halfway into first region
        let pourEvent = engine.handleCrownDelta(0.5)
        if case .crownPouring(let regionId, let progress) = pourEvent {
            #expect(regionId == artwork.regions[0].id)
            #expect(abs(progress - 0.5) < 0.01)
        } else {
            Issue.record("Expected crownPouring, got \(pourEvent)")
        }

        // Complete pouring all regions using the Digital Crown
        var sawCompletion = false
        for i in 0..<artwork.regions.count {
            let delta = (i == 0) ? 0.55 : 1.05
            let event = engine.handleCrownDelta(delta)
            if case .regionFilled(_, _, let newlyCompleted) = event {
                if i == artwork.regions.count - 1 {
                    #expect(newlyCompleted)
                    sawCompletion = true
                } else {
                    #expect(!newlyCompleted)
                }
            } else {
                Issue.record("Expected regionFilled at step \(i), got \(event)")
            }
        }

        #expect(sawCompletion)
        #expect(engine.isComplete)
        #expect(abs(engine.completionRatio - 1.0) < 0.001)
    }

    @Test("Spinning Digital Crown backward drains pour and steps to previous region")
    func digitalCrownReverseDrainsAndStepsBack() {
        let artwork = ArtworkCatalog.sunnyRainbow
        var engine = ColoringEngine(artwork: artwork, crownMode: .fillRegion)

        _ = engine.handleCrownDelta(0.6)
        #expect(abs(engine.crownFillProgress - 0.6) < 0.01)

        // Spin back slightly drains progress
        _ = engine.handleCrownDelta(-0.3)
        #expect(abs(engine.crownFillProgress - 0.3) < 0.01)

        // Spinning back past 0 steps to previous region (wrapping to last region)
        let stepBack = engine.handleCrownDelta(-0.5)
        #expect(stepBack == .activeRegionChanged(regionId: artwork.regions.last!.id))
        #expect(abs(engine.crownFillProgress) < 0.001)
    }

    @Test("Digital Crown color mode cycles forward and backward through swatches")
    func digitalCrownSelectColorMode() {
        var engine = ColoringEngine(
            artwork: ArtworkCatalog.happyDino,
            selectedSwatchId: ColorPalette.red.id,
            crownMode: .selectColor
        )

        let nextEvent = engine.handleCrownDelta(ColoringEngine.crownStepPerColor)
        #expect(nextEvent == .swatchChanged(swatchId: ColorPalette.orange.id))

        let backEvent = engine.handleCrownDelta(-ColoringEngine.crownStepPerColor)
        #expect(backEvent == .swatchChanged(swatchId: ColorPalette.red.id))
    }

    @Test("Undo, Reset, and Eraser work reliably")
    func undoResetAndEraser() {
        var engine = ColoringEngine(artwork: ArtworkCatalog.cuteFish, selectedSwatchId: ColorPalette.sky.id)
        _ = engine.fillRegion("fish_body")
        _ = engine.fillRegion("fish_tail")
        #expect(engine.coloredRegionCount == 2)

        // Erase fish_tail
        _ = engine.selectSwatch(ColorPalette.eraser.id)
        let eraseEvent = engine.fillRegion("fish_tail")
        #expect(eraseEvent == .regionErased(regionId: "fish_tail"))
        #expect(engine.coloredRegionCount == 1)

        // Undo restores fish_tail
        #expect(engine.undo() == .undone)
        #expect(engine.coloredRegionCount == 2)

        // Reset clears all
        #expect(engine.reset() == .reset)
        #expect(engine.coloredRegionCount == 0)

        // Undo after reset brings them back
        #expect(engine.undo() == .undone)
        #expect(engine.coloredRegionCount == 2)
    }

    @Test("ProgressStore saves, loads, and clears coloring progress")
    func progressStorePersistence() {
        let suiteName = "WatchColorCoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ProgressStore(defaults: defaults)
        #expect(store.loadColors(for: "dino").isEmpty)

        store.saveColors(["dino_head": "lime", "dino_belly": "yellow"], for: "dino")
        #expect(store.loadColors(for: "dino") == ["dino_head": "lime", "dino_belly": "yellow"])

        store.saveColors([:], for: "dino")
        #expect(store.loadColors(for: "dino").isEmpty)
    }
}
