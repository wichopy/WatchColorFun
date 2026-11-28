import Foundation
#if os(watchOS)
import WatchKit
#endif

@MainActor
enum HapticManager {
    private static var lastPourTickTime: TimeInterval = 0

    static func playFill() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.click)
        #endif
    }

    static func playPourTick() {
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastPourTickTime > 0.08 else { return }
        lastPourTickTime = now
        #if os(watchOS)
        WKInterfaceDevice.current().play(.directionUp)
        #endif
    }

    static func playColorChange() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.click)
        #endif
    }

    static func playErase() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.directionDown)
        #endif
    }

    static func playCelebrate() {
        #if os(watchOS)
        WKInterfaceDevice.current().play(.success)
        #endif
    }
}
