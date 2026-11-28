// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WatchColorCore",
    platforms: [
        .watchOS(.v10),
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "WatchColorCore",
            targets: ["WatchColorCore"]
        )
    ],
    targets: [
        .target(
            name: "WatchColorCore",
            path: "Sources/WatchColorCore"
        ),
        .testTarget(
            name: "WatchColorCoreTests",
            dependencies: ["WatchColorCore"],
            path: "Tests/WatchColorCoreTests"
        )
    ]
)
