// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StabilityAI",
    platforms: [
        .iOS(.v15),
        .tvOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "StabilityAI",
            targets: ["StabilityAI"]
        ),
    ],
    targets: [
        .target(
            name: "StabilityAI",
            path: "Sources/StabilityAI"
        ),
        .testTarget(
            name: "StabilityAITests",
            dependencies: ["StabilityAI"],
            path: "Tests/StabilityAITests"
        ),
    ]
)
