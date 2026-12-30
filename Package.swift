// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "EdgePad",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "CMultitouch"),
        .target(name: "SliderCore"),
        .executableTarget(name: "EdgePad", dependencies: ["CMultitouch", "SliderCore"]),
        .testTarget(name: "SliderCoreTests", dependencies: ["SliderCore"]),
    ]
)
