// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MinimaxUsageBar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MinimaxUsageBar",
            path: "Sources/MinimaxUsageBar",
            resources: [
                .copy("Resources/MenuBarIcon.png")
            ]
        )
    ]
)
