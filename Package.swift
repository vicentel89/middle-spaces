// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MiddleSpaces",
    platforms: [.macOS(.v13)],
    targets: [
        // Gesture rules and translations. No AppKit, so everything here is unit tested.
        .target(name: "MiddleSpacesCore"),
        // The menu bar app: talks to macOS and draws the interface.
        .executableTarget(name: "MiddleSpaces", dependencies: ["MiddleSpacesCore"]),
        .testTarget(name: "MiddleSpacesCoreTests", dependencies: ["MiddleSpacesCore"]),
    ]
)
