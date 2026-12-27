// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Odin",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "Odin", targets: ["Odin"])],
    targets: [
        .target(name: "Odin"),
        .testTarget(name: "OdinTests", dependencies: ["Odin"], exclude: ["Fixtures"]),
    ],
    swiftLanguageModes: [.v6]
)
