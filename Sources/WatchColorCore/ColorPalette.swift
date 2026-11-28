import Foundation

/// A kid-friendly crayon/paint swatch in the coloring palette.
public struct ColorSwatch: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let red: Double
    public let green: Double
    public let blue: Double
    public let isRainbow: Bool
    public let isEraser: Bool

    public init(
        id: String,
        name: String,
        red: Double,
        green: Double,
        blue: Double,
        isRainbow: Bool = false,
        isEraser: Bool = false
    ) {
        self.id = id
        self.name = name
        self.red = red
        self.green = green
        self.blue = blue
        self.isRainbow = isRainbow
        self.isEraser = isEraser
    }
}

/// Curated bright, joyful color palette designed for high contrast on Apple Watch OLED screens.
public enum ColorPalette {
    public static let red = ColorSwatch(id: "red", name: "Cherry", red: 0.96, green: 0.24, blue: 0.28)
    public static let orange = ColorSwatch(id: "orange", name: "Tangerine", red: 1.00, green: 0.55, blue: 0.14)
    public static let yellow = ColorSwatch(id: "yellow", name: "Sunshine", red: 1.00, green: 0.84, blue: 0.14)
    public static let lime = ColorSwatch(id: "lime", name: "Frog Green", red: 0.34, green: 0.82, blue: 0.27)
    public static let teal = ColorSwatch(id: "teal", name: "Minty", red: 0.12, green: 0.78, blue: 0.72)
    public static let sky = ColorSwatch(id: "sky", name: "Sky Blue", red: 0.20, green: 0.67, blue: 0.98)
    public static let blue = ColorSwatch(id: "blue", name: "Ocean", red: 0.24, green: 0.40, blue: 0.96)
    public static let purple = ColorSwatch(id: "purple", name: "Grape", red: 0.64, green: 0.33, blue: 0.96)
    public static let pink = ColorSwatch(id: "pink", name: "Bubblegum", red: 0.99, green: 0.44, blue: 0.72)
    public static let magenta = ColorSwatch(id: "magenta", name: "Berry", red: 0.90, green: 0.20, blue: 0.56)
    public static let brown = ColorSwatch(id: "brown", name: "Teddy", red: 0.64, green: 0.41, blue: 0.24)
    public static let cream = ColorSwatch(id: "cream", name: "Vanilla", red: 1.00, green: 0.94, blue: 0.78)
    public static let rainbow = ColorSwatch(id: "rainbow", name: "Magic", red: 1.00, green: 0.40, blue: 0.60, isRainbow: true)
    public static let eraser = ColorSwatch(id: "eraser", name: "Eraser", red: 0.98, green: 0.98, blue: 0.98, isEraser: true)

    /// Standard paintable solid swatches (excludes rainbow wand and eraser).
    public static let solids: [ColorSwatch] = [
        red, orange, yellow, lime, teal, sky, blue, purple, pink, magenta, brown, cream
    ]

    /// Full selectable palette shown in the watch color picker.
    public static let all: [ColorSwatch] = solids + [rainbow, eraser]

    private static let byId: [String: ColorSwatch] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    public static func swatch(for id: String) -> ColorSwatch? {
        byId[id]
    }

    public static func index(of id: String) -> Int {
        all.firstIndex(where: { $0.id == id }) ?? 0
    }

    /// Picks a vibrant solid color for the Magic Rainbow tool, cycling nicely across regions.
    public static func rainbowSolid(step: Int) -> ColorSwatch {
        let vivid = [red, orange, yellow, lime, teal, sky, purple, pink]
        let idx = abs(step) % vivid.count
        return vivid[idx]
    }
}
