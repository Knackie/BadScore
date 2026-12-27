// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScoreKit",
    platforms: [.watchOS(.v11), .macOS(.v14)],
    products: [.library(name: "ScoreKit", targets: ["ScoreKit"])],
    targets: [
        .target(name: "ScoreKit"),
        .testTarget(name: "ScoreKitTests", dependencies: ["ScoreKit"])
    ]
)
