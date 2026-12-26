// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HolaCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "HolaCore", targets: ["HolaCore"]),
    ],
    targets: [
        .target(name: "HolaCore"),
        .testTarget(name: "HolaCoreTests", dependencies: ["HolaCore"]),
    ]
)
