import CoreGraphics
import Foundation

/// Curated set of 8 bold, chunky, kid-friendly coloring pages designed for Apple Watch screens.
public enum ArtworkCatalog {
    public static let all: [ColoringArtwork] = [
        happyDino,
        spaceRocket,
        sunnyRainbow,
        friendlyButterfly,
        iceCreamCone,
        cuteFish,
        superCar,
        magicCastle
    ]

    public static func artwork(for id: String) -> ColoringArtwork? {
        all.first { $0.id == id }
    }

    // MARK: - Helper builders

    private static func fluffyCloud(cx: CGFloat, cy: CGFloat, w: CGFloat, h: CGFloat) -> [PathCommand] {
        let left = cx - w * 0.5
        let right = cx + w * 0.5
        let bottom = cy + h * 0.45
        let midY = cy + h * 0.05
        return [
            .move(CGPoint(x: left + w * 0.16, y: bottom)),
            .quadCurve(
                to: CGPoint(x: left + w * 0.10, y: midY),
                control: CGPoint(x: left - w * 0.04, y: bottom - h * 0.10)
            ),
            .quadCurve(
                to: CGPoint(x: cx - w * 0.16, y: cy - h * 0.25),
                control: CGPoint(x: left + w * 0.10, y: cy - h * 0.32)
            ),
            .quadCurve(
                to: CGPoint(x: cx + w * 0.20, y: cy - h * 0.22),
                control: CGPoint(x: cx + w * 0.02, y: cy - h * 0.58)
            ),
            .quadCurve(
                to: CGPoint(x: right - w * 0.08, y: midY),
                control: CGPoint(x: right - w * 0.04, y: cy - h * 0.30)
            ),
            .quadCurve(
                to: CGPoint(x: right - w * 0.16, y: bottom),
                control: CGPoint(x: right + w * 0.04, y: bottom - h * 0.08)
            ),
            .close
        ]
    }

    private static let inkRGB = (r: 0.13, g: 0.15, b: 0.22)
    private static let blushRGB = (r: 0.99, g: 0.58, b: 0.68)

    // MARK: - 1. Happy Dino 🦕

    public static let happyDino = ColoringArtwork(
        id: "dino",
        title: "Happy Dino",
        emoji: "🦕",
        backdropRGB: (0.87, 0.97, 0.89),
        regions: [
            // Tail sweeping right
            ColorRegion(
                id: "dino_tail",
                name: "Tail",
                suggestedColorId: "lime",
                commands: [
                    .move(CGPoint(x: 0.62, y: 0.56)),
                    .quadCurve(to: CGPoint(x: 0.93, y: 0.58), control: CGPoint(x: 0.82, y: 0.52)),
                    .quadCurve(to: CGPoint(x: 0.64, y: 0.76), control: CGPoint(x: 0.84, y: 0.77)),
                    .close
                ]
            ),
            // Back plates along neck/back
            ColorRegion(
                id: "dino_plate_1",
                name: "Top Spike",
                suggestedColorId: "orange",
                commands: [
                    .move(CGPoint(x: 0.44, y: 0.26)),
                    .quadCurve(to: CGPoint(x: 0.55, y: 0.29), control: CGPoint(x: 0.55, y: 0.18)),
                    .line(CGPoint(x: 0.46, y: 0.38)),
                    .close
                ]
            ),
            ColorRegion(
                id: "dino_plate_2",
                name: "Middle Spike",
                suggestedColorId: "yellow",
                commands: [
                    .move(CGPoint(x: 0.49, y: 0.40)),
                    .quadCurve(to: CGPoint(x: 0.62, y: 0.43), control: CGPoint(x: 0.62, y: 0.32)),
                    .line(CGPoint(x: 0.55, y: 0.52)),
                    .close
                ]
            ),
            ColorRegion(
                id: "dino_plate_3",
                name: "Back Spike",
                suggestedColorId: "orange",
                commands: [
                    .move(CGPoint(x: 0.60, y: 0.49)),
                    .quadCurve(to: CGPoint(x: 0.74, y: 0.55), control: CGPoint(x: 0.75, y: 0.43)),
                    .line(CGPoint(x: 0.64, y: 0.60)),
                    .close
                ]
            ),
            // Legs
            ColorRegion(
                id: "dino_leg_front",
                name: "Front Leg",
                suggestedColorId: "teal",
                commands: [
                    .rect(CGRect(x: 0.31, y: 0.70, width: 0.15, height: 0.21), cornerRadius: 0.06)
                ]
            ),
            ColorRegion(
                id: "dino_leg_back",
                name: "Back Leg",
                suggestedColorId: "teal",
                commands: [
                    .rect(CGRect(x: 0.54, y: 0.70, width: 0.16, height: 0.21), cornerRadius: 0.06)
                ]
            ),
            // Main plump body + neck
            ColorRegion(
                id: "dino_body",
                name: "Body",
                suggestedColorId: "lime",
                commands: [
                    .move(CGPoint(x: 0.32, y: 0.31)),
                    .line(CGPoint(x: 0.46, y: 0.31)),
                    .quadCurve(to: CGPoint(x: 0.56, y: 0.50), control: CGPoint(x: 0.48, y: 0.46)),
                    .quadCurve(to: CGPoint(x: 0.72, y: 0.66), control: CGPoint(x: 0.74, y: 0.52)),
                    .quadCurve(to: CGPoint(x: 0.48, y: 0.78), control: CGPoint(x: 0.68, y: 0.79)),
                    .quadCurve(to: CGPoint(x: 0.26, y: 0.65), control: CGPoint(x: 0.28, y: 0.78)),
                    .quadCurve(to: CGPoint(x: 0.32, y: 0.31), control: CGPoint(x: 0.27, y: 0.48)),
                    .close
                ]
            ),
            // Cute tummy patch
            ColorRegion(
                id: "dino_belly",
                name: "Belly",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.33, y: 0.54, width: 0.24, height: 0.20))
                ]
            ),
            // Friendly rounded head facing left
            ColorRegion(
                id: "dino_head",
                name: "Head",
                suggestedColorId: "lime",
                commands: [
                    .rect(CGRect(x: 0.14, y: 0.14, width: 0.34, height: 0.22), cornerRadius: 0.10)
                ]
            )
        ],
        details: [
            // Eye
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.26, y: 0.19, width: 0.055, height: 0.055))
            ]),
            // Eye shine
            DecorativeDetail(style: .fill(r: 1, g: 1, b: 1), commands: [
                .ellipse(CGRect(x: 0.272, y: 0.20, width: 0.022, height: 0.022))
            ]),
            // Rosy cheek
            DecorativeDetail(style: .fill(r: blushRGB.r, g: blushRGB.g, b: blushRGB.b), commands: [
                .ellipse(CGRect(x: 0.31, y: 0.255, width: 0.055, height: 0.035))
            ]),
            // Smile
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.022), commands: [
                .move(CGPoint(x: 0.17, y: 0.28)),
                .quadCurve(to: CGPoint(x: 0.28, y: 0.295), control: CGPoint(x: 0.22, y: 0.33))
            ])
        ]
    )

    // MARK: - 2. Space Rocket 🚀

    public static let spaceRocket = ColoringArtwork(
        id: "rocket",
        title: "Space Rocket",
        emoji: "🚀",
        backdropRGB: (0.86, 0.91, 0.99),
        regions: [
            // Stars in space
            ColorRegion(
                id: "rocket_star_left",
                name: "Left Star",
                suggestedColorId: "yellow",
                commands: [
                    .star(center: CGPoint(x: 0.17, y: 0.24), outerRadius: 0.095, innerRadius: 0.045, points: 5)
                ]
            ),
            ColorRegion(
                id: "rocket_star_right",
                name: "Right Star",
                suggestedColorId: "yellow",
                commands: [
                    .star(center: CGPoint(x: 0.83, y: 0.30), outerRadius: 0.085, innerRadius: 0.040, points: 5)
                ]
            ),
            // Outer booster flame
            ColorRegion(
                id: "rocket_flame_outer",
                name: "Big Flame",
                suggestedColorId: "orange",
                commands: [
                    .move(CGPoint(x: 0.39, y: 0.72)),
                    .quadCurve(to: CGPoint(x: 0.50, y: 0.94), control: CGPoint(x: 0.36, y: 0.86)),
                    .quadCurve(to: CGPoint(x: 0.61, y: 0.72), control: CGPoint(x: 0.64, y: 0.86)),
                    .close
                ]
            ),
            // Inner booster flame
            ColorRegion(
                id: "rocket_flame_inner",
                name: "Inner Flame",
                suggestedColorId: "yellow",
                commands: [
                    .move(CGPoint(x: 0.44, y: 0.73)),
                    .quadCurve(to: CGPoint(x: 0.50, y: 0.86), control: CGPoint(x: 0.43, y: 0.81)),
                    .quadCurve(to: CGPoint(x: 0.56, y: 0.73), control: CGPoint(x: 0.57, y: 0.81)),
                    .close
                ]
            ),
            // Left & right fins
            ColorRegion(
                id: "rocket_fin_left",
                name: "Left Fin",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.34, y: 0.53)),
                    .quadCurve(to: CGPoint(x: 0.18, y: 0.77), control: CGPoint(x: 0.19, y: 0.60)),
                    .line(CGPoint(x: 0.36, y: 0.72)),
                    .close
                ]
            ),
            ColorRegion(
                id: "rocket_fin_right",
                name: "Right Fin",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.66, y: 0.53)),
                    .quadCurve(to: CGPoint(x: 0.82, y: 0.77), control: CGPoint(x: 0.81, y: 0.60)),
                    .line(CGPoint(x: 0.64, y: 0.72)),
                    .close
                ]
            ),
            // Main rocket body
            ColorRegion(
                id: "rocket_body",
                name: "Rocket Body",
                suggestedColorId: "cream",
                commands: [
                    .move(CGPoint(x: 0.35, y: 0.31)),
                    .line(CGPoint(x: 0.65, y: 0.31)),
                    .quadCurve(to: CGPoint(x: 0.64, y: 0.73), control: CGPoint(x: 0.71, y: 0.52)),
                    .line(CGPoint(x: 0.36, y: 0.73)),
                    .quadCurve(to: CGPoint(x: 0.35, y: 0.31), control: CGPoint(x: 0.29, y: 0.52)),
                    .close
                ]
            ),
            // Nose cone
            ColorRegion(
                id: "rocket_nose",
                name: "Nose Cone",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.35, y: 0.31)),
                    .quadCurve(to: CGPoint(x: 0.50, y: 0.08), control: CGPoint(x: 0.39, y: 0.16)),
                    .quadCurve(to: CGPoint(x: 0.65, y: 0.31), control: CGPoint(x: 0.61, y: 0.16)),
                    .close
                ]
            ),
            // Porthole window
            ColorRegion(
                id: "rocket_window",
                name: "Window",
                suggestedColorId: "sky",
                commands: [
                    .ellipse(CGRect(x: 0.40, y: 0.41, width: 0.20, height: 0.20))
                ]
            )
        ],
        details: [
            // Window glare
            DecorativeDetail(style: .stroke(r: 1, g: 1, b: 1, lineWidth: 0.022), commands: [
                .move(CGPoint(x: 0.44, y: 0.48)),
                .quadCurve(to: CGPoint(x: 0.49, y: 0.44), control: CGPoint(x: 0.45, y: 0.45))
            ])
        ]
    )

    // MARK: - 3. Sunny Rainbow 🌈

    public static let sunnyRainbow = ColoringArtwork(
        id: "rainbow",
        title: "Sunny Rainbow",
        emoji: "🌈",
        backdropRGB: (0.87, 0.95, 1.00),
        regions: [
            // Sun in upper-right corner
            ColorRegion(
                id: "rainbow_sun",
                name: "Sun",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.70, y: 0.09, width: 0.22, height: 0.22))
                ]
            ),
            // 4 chunky rainbow bands centered at (0.50, 0.72)
            ColorRegion(
                id: "rainbow_arc_1",
                name: "Top Band",
                suggestedColorId: "red",
                commands: [
                    .rainbowBand(center: CGPoint(x: 0.50, y: 0.72), outerRadius: 0.42, innerRadius: 0.33, startAngle: .pi, endAngle: .pi * 2)
                ]
            ),
            ColorRegion(
                id: "rainbow_arc_2",
                name: "Second Band",
                suggestedColorId: "orange",
                commands: [
                    .rainbowBand(center: CGPoint(x: 0.50, y: 0.72), outerRadius: 0.33, innerRadius: 0.24, startAngle: .pi, endAngle: .pi * 2)
                ]
            ),
            ColorRegion(
                id: "rainbow_arc_3",
                name: "Third Band",
                suggestedColorId: "yellow",
                commands: [
                    .rainbowBand(center: CGPoint(x: 0.50, y: 0.72), outerRadius: 0.24, innerRadius: 0.15, startAngle: .pi, endAngle: .pi * 2)
                ]
            ),
            ColorRegion(
                id: "rainbow_arc_4",
                name: "Inner Band",
                suggestedColorId: "sky",
                commands: [
                    .rainbowBand(center: CGPoint(x: 0.50, y: 0.72), outerRadius: 0.15, innerRadius: 0.06, startAngle: .pi, endAngle: .pi * 2)
                ]
            ),
            // Fluffy left & right clouds
            ColorRegion(
                id: "rainbow_cloud_left",
                name: "Left Cloud",
                suggestedColorId: "cream",
                commands: fluffyCloud(cx: 0.23, cy: 0.75, w: 0.34, h: 0.22)
            ),
            ColorRegion(
                id: "rainbow_cloud_right",
                name: "Right Cloud",
                suggestedColorId: "cream",
                commands: fluffyCloud(cx: 0.77, cy: 0.75, w: 0.34, h: 0.22)
            )
        ],
        details: [
            // Sun eyes & happy smile
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.76, y: 0.165, width: 0.028, height: 0.028)),
                .ellipse(CGRect(x: 0.83, y: 0.165, width: 0.028, height: 0.028))
            ]),
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.018), commands: [
                .move(CGPoint(x: 0.77, y: 0.22)),
                .quadCurve(to: CGPoint(x: 0.85, y: 0.22), control: CGPoint(x: 0.81, y: 0.265))
            ])
        ]
    )

    // MARK: - 4. Friendly Butterfly 🦋

    public static let friendlyButterfly = ColoringArtwork(
        id: "butterfly",
        title: "Butterfly",
        emoji: "🦋",
        backdropRGB: (0.98, 0.91, 0.98),
        regions: [
            // Lower wings
            ColorRegion(
                id: "bfly_lower_left",
                name: "Bottom Left Wing",
                suggestedColorId: "purple",
                commands: [
                    .move(CGPoint(x: 0.46, y: 0.56)),
                    .curve(
                        to: CGPoint(x: 0.22, y: 0.83),
                        control1: CGPoint(x: 0.16, y: 0.58),
                        control2: CGPoint(x: 0.10, y: 0.78)
                    ),
                    .curve(
                        to: CGPoint(x: 0.47, y: 0.74),
                        control1: CGPoint(x: 0.34, y: 0.88),
                        control2: CGPoint(x: 0.46, y: 0.82)
                    ),
                    .close
                ]
            ),
            ColorRegion(
                id: "bfly_lower_right",
                name: "Bottom Right Wing",
                suggestedColorId: "purple",
                commands: [
                    .move(CGPoint(x: 0.54, y: 0.56)),
                    .curve(
                        to: CGPoint(x: 0.78, y: 0.83),
                        control1: CGPoint(x: 0.84, y: 0.58),
                        control2: CGPoint(x: 0.90, y: 0.78)
                    ),
                    .curve(
                        to: CGPoint(x: 0.53, y: 0.74),
                        control1: CGPoint(x: 0.66, y: 0.88),
                        control2: CGPoint(x: 0.54, y: 0.82)
                    ),
                    .close
                ]
            ),
            // Upper wings
            ColorRegion(
                id: "bfly_upper_left",
                name: "Top Left Wing",
                suggestedColorId: "pink",
                commands: [
                    .move(CGPoint(x: 0.46, y: 0.44)),
                    .curve(
                        to: CGPoint(x: 0.12, y: 0.27),
                        control1: CGPoint(x: 0.34, y: 0.16),
                        control2: CGPoint(x: 0.10, y: 0.14)
                    ),
                    .curve(
                        to: CGPoint(x: 0.46, y: 0.58),
                        control1: CGPoint(x: 0.10, y: 0.48),
                        control2: CGPoint(x: 0.28, y: 0.60)
                    ),
                    .close
                ]
            ),
            ColorRegion(
                id: "bfly_upper_right",
                name: "Top Right Wing",
                suggestedColorId: "pink",
                commands: [
                    .move(CGPoint(x: 0.54, y: 0.44)),
                    .curve(
                        to: CGPoint(x: 0.88, y: 0.27),
                        control1: CGPoint(x: 0.66, y: 0.16),
                        control2: CGPoint(x: 0.90, y: 0.14)
                    ),
                    .curve(
                        to: CGPoint(x: 0.54, y: 0.58),
                        control1: CGPoint(x: 0.90, y: 0.48),
                        control2: CGPoint(x: 0.72, y: 0.60)
                    ),
                    .close
                ]
            ),
            // Big wing spots
            ColorRegion(
                id: "bfly_spot_left",
                name: "Left Spot",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.19, y: 0.30, width: 0.14, height: 0.14))
                ]
            ),
            ColorRegion(
                id: "bfly_spot_right",
                name: "Right Spot",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.67, y: 0.30, width: 0.14, height: 0.14))
                ]
            ),
            // Center body
            ColorRegion(
                id: "bfly_body",
                name: "Body",
                suggestedColorId: "teal",
                commands: [
                    .rect(CGRect(x: 0.44, y: 0.38, width: 0.12, height: 0.42), cornerRadius: 0.06)
                ]
            ),
            // Head
            ColorRegion(
                id: "bfly_head",
                name: "Head",
                suggestedColorId: "sky",
                commands: [
                    .ellipse(CGRect(x: 0.42, y: 0.23, width: 0.16, height: 0.16))
                ]
            )
        ],
        details: [
            // Antennae
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.022), commands: [
                .move(CGPoint(x: 0.47, y: 0.24)),
                .quadCurve(to: CGPoint(x: 0.38, y: 0.12), control: CGPoint(x: 0.44, y: 0.14)),
                .move(CGPoint(x: 0.53, y: 0.24)),
                .quadCurve(to: CGPoint(x: 0.62, y: 0.12), control: CGPoint(x: 0.56, y: 0.14))
            ]),
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.355, y: 0.10, width: 0.045, height: 0.045)),
                .ellipse(CGRect(x: 0.60, y: 0.10, width: 0.045, height: 0.045)),
                // Cute eyes
                .ellipse(CGRect(x: 0.455, y: 0.285, width: 0.028, height: 0.028)),
                .ellipse(CGRect(x: 0.517, y: 0.285, width: 0.028, height: 0.028))
            ]),
            // Smile
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.018), commands: [
                .move(CGPoint(x: 0.47, y: 0.335)),
                .quadCurve(to: CGPoint(x: 0.53, y: 0.335), control: CGPoint(x: 0.50, y: 0.365))
            ])
        ]
    )

    // MARK: - 5. Ice Cream Cone 🍦

    public static let iceCreamCone = ColoringArtwork(
        id: "icecream",
        title: "Ice Cream",
        emoji: "🍦",
        backdropRGB: (1.00, 0.94, 0.88),
        regions: [
            // Waffle cone
            ColorRegion(
                id: "ic_cone",
                name: "Cone",
                suggestedColorId: "brown",
                commands: [
                    .polygon([
                        CGPoint(x: 0.31, y: 0.56),
                        CGPoint(x: 0.69, y: 0.56),
                        CGPoint(x: 0.50, y: 0.93)
                    ])
                ]
            ),
            // Bottom scoop
            ColorRegion(
                id: "ic_scoop_bottom",
                name: "Bottom Scoop",
                suggestedColorId: "teal",
                commands: [
                    .ellipse(CGRect(x: 0.26, y: 0.41, width: 0.48, height: 0.24))
                ]
            ),
            // Middle scoop
            ColorRegion(
                id: "ic_scoop_middle",
                name: "Middle Scoop",
                suggestedColorId: "pink",
                commands: [
                    .ellipse(CGRect(x: 0.29, y: 0.27, width: 0.42, height: 0.23))
                ]
            ),
            // Top scoop
            ColorRegion(
                id: "ic_scoop_top",
                name: "Top Scoop",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.33, y: 0.14, width: 0.34, height: 0.22))
                ]
            ),
            // Melting frosting cap
            ColorRegion(
                id: "ic_drizzle",
                name: "Frosting",
                suggestedColorId: "magenta",
                commands: [
                    .move(CGPoint(x: 0.36, y: 0.21)),
                    .quadCurve(to: CGPoint(x: 0.50, y: 0.13), control: CGPoint(x: 0.39, y: 0.13)),
                    .quadCurve(to: CGPoint(x: 0.64, y: 0.21), control: CGPoint(x: 0.61, y: 0.13)),
                    .quadCurve(to: CGPoint(x: 0.55, y: 0.24), control: CGPoint(x: 0.61, y: 0.28)),
                    .quadCurve(to: CGPoint(x: 0.45, y: 0.24), control: CGPoint(x: 0.50, y: 0.20)),
                    .quadCurve(to: CGPoint(x: 0.36, y: 0.21), control: CGPoint(x: 0.39, y: 0.28)),
                    .close
                ]
            ),
            // Cherry on top
            ColorRegion(
                id: "ic_cherry",
                name: "Cherry",
                suggestedColorId: "red",
                commands: [
                    .ellipse(CGRect(x: 0.44, y: 0.06, width: 0.12, height: 0.11))
                ]
            )
        ],
        details: [
            // Waffle criss-cross lines
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.015), commands: [
                .move(CGPoint(x: 0.38, y: 0.58)),
                .line(CGPoint(x: 0.56, y: 0.79)),
                .move(CGPoint(x: 0.49, y: 0.58)),
                .line(CGPoint(x: 0.61, y: 0.72)),
                .move(CGPoint(x: 0.62, y: 0.58)),
                .line(CGPoint(x: 0.44, y: 0.79)),
                .move(CGPoint(x: 0.51, y: 0.58)),
                .line(CGPoint(x: 0.39, y: 0.72))
            ]),
            // Cute kawaii eyes & smile on middle scoop
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.42, y: 0.385, width: 0.032, height: 0.032)),
                .ellipse(CGRect(x: 0.548, y: 0.385, width: 0.032, height: 0.032))
            ]),
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.018), commands: [
                .move(CGPoint(x: 0.47, y: 0.425)),
                .quadCurve(to: CGPoint(x: 0.53, y: 0.425), control: CGPoint(x: 0.50, y: 0.46))
            ])
        ]
    )

    // MARK: - 6. Cute Fish 🐠

    public static let cuteFish = ColoringArtwork(
        id: "fish",
        title: "Happy Fish",
        emoji: "🐠",
        backdropRGB: (0.84, 0.96, 0.99),
        regions: [
            // Bubbles floating up right
            ColorRegion(
                id: "fish_bubble_1",
                name: "Big Bubble",
                suggestedColorId: "sky",
                commands: [
                    .ellipse(CGRect(x: 0.78, y: 0.14, width: 0.13, height: 0.13))
                ]
            ),
            ColorRegion(
                id: "fish_bubble_2",
                name: "Little Bubble",
                suggestedColorId: "teal",
                commands: [
                    .ellipse(CGRect(x: 0.81, y: 0.32, width: 0.10, height: 0.10))
                ]
            ),
            // Tail fin
            ColorRegion(
                id: "fish_tail",
                name: "Tail Fin",
                suggestedColorId: "yellow",
                commands: [
                    .move(CGPoint(x: 0.30, y: 0.53)),
                    .quadCurve(to: CGPoint(x: 0.08, y: 0.31), control: CGPoint(x: 0.18, y: 0.36)),
                    .quadCurve(to: CGPoint(x: 0.14, y: 0.54), control: CGPoint(x: 0.15, y: 0.46)),
                    .quadCurve(to: CGPoint(x: 0.08, y: 0.77), control: CGPoint(x: 0.15, y: 0.62)),
                    .quadCurve(to: CGPoint(x: 0.30, y: 0.56), control: CGPoint(x: 0.18, y: 0.72)),
                    .close
                ]
            ),
            // Top dorsal fin
            ColorRegion(
                id: "fish_top_fin",
                name: "Top Fin",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.37, y: 0.35)),
                    .quadCurve(to: CGPoint(x: 0.64, y: 0.36), control: CGPoint(x: 0.49, y: 0.14)),
                    .close
                ]
            ),
            // Bottom fin
            ColorRegion(
                id: "fish_bottom_fin",
                name: "Bottom Fin",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.41, y: 0.72)),
                    .quadCurve(to: CGPoint(x: 0.58, y: 0.73), control: CGPoint(x: 0.47, y: 0.90)),
                    .close
                ]
            ),
            // Plump fish body
            ColorRegion(
                id: "fish_body",
                name: "Fish Body",
                suggestedColorId: "orange",
                commands: [
                    .ellipse(CGRect(x: 0.26, y: 0.32, width: 0.56, height: 0.44))
                ]
            ),
            // Stripe 1
            ColorRegion(
                id: "fish_stripe_1",
                name: "Back Stripe",
                suggestedColorId: "cream",
                commands: [
                    .rect(CGRect(x: 0.39, y: 0.38, width: 0.085, height: 0.32), cornerRadius: 0.04)
                ]
            ),
            // Stripe 2
            ColorRegion(
                id: "fish_stripe_2",
                name: "Front Stripe",
                suggestedColorId: "yellow",
                commands: [
                    .rect(CGRect(x: 0.52, y: 0.35, width: 0.09, height: 0.38), cornerRadius: 0.04)
                ]
            )
        ],
        details: [
            // Big glossy eye
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.67, y: 0.45, width: 0.065, height: 0.065))
            ]),
            DecorativeDetail(style: .fill(r: 1, g: 1, b: 1), commands: [
                .ellipse(CGRect(x: 0.695, y: 0.465, width: 0.025, height: 0.025))
            ]),
            // Happy smile
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.022), commands: [
                .move(CGPoint(x: 0.69, y: 0.60)),
                .quadCurve(to: CGPoint(x: 0.79, y: 0.57), control: CGPoint(x: 0.75, y: 0.64))
            ])
        ]
    )

    // MARK: - 7. Super Car 🚗

    public static let superCar = ColoringArtwork(
        id: "car",
        title: "Super Car",
        emoji: "🚗",
        backdropRGB: (0.94, 0.95, 1.00),
        regions: [
            // Corner sun
            ColorRegion(
                id: "car_sun",
                name: "Sun",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.73, y: 0.09, width: 0.18, height: 0.18))
                ]
            ),
            // Car roof / cabin
            ColorRegion(
                id: "car_cabin",
                name: "Roof",
                suggestedColorId: "red",
                commands: [
                    .move(CGPoint(x: 0.22, y: 0.52)),
                    .quadCurve(to: CGPoint(x: 0.34, y: 0.28), control: CGPoint(x: 0.25, y: 0.30)),
                    .line(CGPoint(x: 0.62, y: 0.28)),
                    .quadCurve(to: CGPoint(x: 0.75, y: 0.52), control: CGPoint(x: 0.72, y: 0.30)),
                    .close
                ]
            ),
            // Back & front windows
            ColorRegion(
                id: "car_window_back",
                name: "Back Window",
                suggestedColorId: "sky",
                commands: [
                    .rect(CGRect(x: 0.30, y: 0.33, width: 0.16, height: 0.16), cornerRadius: 0.04)
                ]
            ),
            ColorRegion(
                id: "car_window_front",
                name: "Front Window",
                suggestedColorId: "sky",
                commands: [
                    .rect(CGRect(x: 0.50, y: 0.33, width: 0.17, height: 0.16), cornerRadius: 0.04)
                ]
            ),
            // Main car body
            ColorRegion(
                id: "car_body",
                name: "Car Body",
                suggestedColorId: "red",
                commands: [
                    .rect(CGRect(x: 0.09, y: 0.49, width: 0.82, height: 0.24), cornerRadius: 0.10)
                ]
            ),
            // Headlight
            ColorRegion(
                id: "car_headlight",
                name: "Headlight",
                suggestedColorId: "yellow",
                commands: [
                    .ellipse(CGRect(x: 0.77, y: 0.54, width: 0.11, height: 0.11))
                ]
            ),
            // Front & back wheels
            ColorRegion(
                id: "car_wheel_back",
                name: "Back Wheel",
                suggestedColorId: "blue",
                commands: [
                    .ellipse(CGRect(x: 0.18, y: 0.62, width: 0.22, height: 0.22))
                ]
            ),
            ColorRegion(
                id: "car_wheel_front",
                name: "Front Wheel",
                suggestedColorId: "blue",
                commands: [
                    .ellipse(CGRect(x: 0.60, y: 0.62, width: 0.22, height: 0.22))
                ]
            )
        ],
        details: [
            // Hubcaps
            DecorativeDetail(style: .fill(r: 0.96, g: 0.97, b: 0.99), commands: [
                .ellipse(CGRect(x: 0.245, y: 0.685, width: 0.09, height: 0.09)),
                .ellipse(CGRect(x: 0.665, y: 0.685, width: 0.09, height: 0.09))
            ]),
            // Road line
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.022), commands: [
                .move(CGPoint(x: 0.08, y: 0.86)),
                .line(CGPoint(x: 0.92, y: 0.86))
            ])
        ]
    )

    // MARK: - 8. Magic Castle 🏰

    public static let magicCastle = ColoringArtwork(
        id: "castle",
        title: "Magic Castle",
        emoji: "🏰",
        backdropRGB: (0.93, 0.90, 1.00),
        regions: [
            // Waving flag on top
            ColorRegion(
                id: "castle_flag",
                name: "Flag",
                suggestedColorId: "pink",
                commands: [
                    .polygon([
                        CGPoint(x: 0.50, y: 0.07),
                        CGPoint(x: 0.70, y: 0.12),
                        CGPoint(x: 0.50, y: 0.18)
                    ])
                ]
            ),
            // Center spire roof
            ColorRegion(
                id: "castle_roof_center",
                name: "Center Roof",
                suggestedColorId: "purple",
                commands: [
                    .polygon([
                        CGPoint(x: 0.34, y: 0.42),
                        CGPoint(x: 0.50, y: 0.19),
                        CGPoint(x: 0.66, y: 0.42)
                    ])
                ]
            ),
            // Left & right tower roofs
            ColorRegion(
                id: "castle_roof_left",
                name: "Left Roof",
                suggestedColorId: "blue",
                commands: [
                    .polygon([
                        CGPoint(x: 0.11, y: 0.47),
                        CGPoint(x: 0.23, y: 0.27),
                        CGPoint(x: 0.35, y: 0.47)
                    ])
                ]
            ),
            ColorRegion(
                id: "castle_roof_right",
                name: "Right Roof",
                suggestedColorId: "blue",
                commands: [
                    .polygon([
                        CGPoint(x: 0.65, y: 0.47),
                        CGPoint(x: 0.77, y: 0.27),
                        CGPoint(x: 0.89, y: 0.47)
                    ])
                ]
            ),
            // Left & right towers
            ColorRegion(
                id: "castle_tower_left",
                name: "Left Tower",
                suggestedColorId: "cream",
                commands: [
                    .rect(CGRect(x: 0.13, y: 0.47, width: 0.20, height: 0.42), cornerRadius: 0.02)
                ]
            ),
            ColorRegion(
                id: "castle_tower_right",
                name: "Right Tower",
                suggestedColorId: "cream",
                commands: [
                    .rect(CGRect(x: 0.67, y: 0.47, width: 0.20, height: 0.42), cornerRadius: 0.02)
                ]
            ),
            // Center castle keep wall
            ColorRegion(
                id: "castle_wall",
                name: "Castle Wall",
                suggestedColorId: "yellow",
                commands: [
                    .rect(CGRect(x: 0.33, y: 0.42, width: 0.34, height: 0.47), cornerRadius: 0.02)
                ]
            ),
            // Arched wooden gate
            ColorRegion(
                id: "castle_gate",
                name: "Castle Gate",
                suggestedColorId: "brown",
                commands: [
                    .move(CGPoint(x: 0.40, y: 0.89)),
                    .line(CGPoint(x: 0.40, y: 0.69)),
                    .quadCurve(to: CGPoint(x: 0.60, y: 0.69), control: CGPoint(x: 0.50, y: 0.55)),
                    .line(CGPoint(x: 0.60, y: 0.89)),
                    .close
                ]
            )
        ],
        details: [
            // Flagpole
            DecorativeDetail(style: .stroke(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b, lineWidth: 0.02), commands: [
                .move(CGPoint(x: 0.50, y: 0.07)),
                .line(CGPoint(x: 0.50, y: 0.20))
            ]),
            // Cute windows
            DecorativeDetail(style: .fill(r: inkRGB.r, g: inkRGB.g, b: inkRGB.b), commands: [
                .ellipse(CGRect(x: 0.20, y: 0.57, width: 0.06, height: 0.08)),
                .ellipse(CGRect(x: 0.74, y: 0.57, width: 0.06, height: 0.08)),
                .ellipse(CGRect(x: 0.47, y: 0.48, width: 0.06, height: 0.08))
            ])
        ]
    )
}
