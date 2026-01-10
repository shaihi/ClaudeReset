// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClaudeReset",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ClaudeReset", targets: ["ClaudeReset"])
    ],
    targets: [
        .executableTarget(
            name: "ClaudeReset",
            path: "Sources/ClaudeReset"
        ),
        .testTarget(
            name: "ClaudeResetTests",
            dependencies: ["ClaudeReset"],
            path: "Tests/ClaudeResetTests"
        )
    ]
)
