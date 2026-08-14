// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AINativeiOSAssistantCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AssistantCore",
            targets: ["AssistantCore"]
        )
    ],
    targets: [
        .target(
            name: "AssistantCore",
            path: "Sources/AssistantCore"
        ),
        .testTarget(
            name: "AssistantCoreTests",
            dependencies: ["AssistantCore"],
            path: "Tests/AssistantCoreTests"
        )
    ]
)

