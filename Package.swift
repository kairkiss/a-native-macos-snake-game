// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "WindowSnake",
    platforms: [
        .macOS(.v14) // Use macOS 14 for latest SwiftUI/AppKit features
    ],
    targets: [
        .executableTarget(
            name: "WindowSnake")
    ]
)