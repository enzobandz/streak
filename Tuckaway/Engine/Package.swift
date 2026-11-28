// swift-tools-version:5.10
// TuckawayCore: the platform-independent game engine (rules, solver, generator,
// progression, saves, entitlement and ad policy). It has no UIKit/SwiftUI
// dependency so it builds and is tested on both iOS and Linux CI.
import PackageDescription

let package = Package(
    name: "TuckawayCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "TuckawayCore", targets: ["TuckawayCore"]),
        .executable(name: "tuckaway-tool", targets: ["TuckawayTool"]),
    ],
    targets: [
        .target(
            name: "TuckawayCore",
            resources: [.process("Resources")],
            swiftSettings: [.enableUpcomingFeature("StrictConcurrency")]
        ),
        .executableTarget(name: "TuckawayTool", dependencies: ["TuckawayCore"]),
        .testTarget(name: "TuckawayCoreTests", dependencies: ["TuckawayCore"]),
    ]
)
