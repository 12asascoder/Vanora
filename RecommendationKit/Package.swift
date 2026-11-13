// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RecommendationKit",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "RecommendationKit", targets: ["RecommendationKit"])
    ],
    targets: [
        .target(name: "RecommendationKit"),
        .testTarget(name: "RecommendationKitTests", dependencies: ["RecommendationKit"])
    ]
)
