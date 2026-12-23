// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Ghostbar",
    platforms: [.macOS(.v13)],
    targets: [
        .target(
            name: "GhostbarCore",
            path: "Sources/GhostbarCore"
        ),
        .executableTarget(
            name: "Ghostbar",
            dependencies: ["GhostbarCore"],
            path: "Sources/Ghostbar",
            linkerSettings: [.linkedFramework("Carbon")]
        ),
        .testTarget(
            name: "GhostbarTests",
            dependencies: ["GhostbarCore"],
            path: "Tests/GhostbarTests"
        )
    ]
)
