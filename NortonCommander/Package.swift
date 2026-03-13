// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NortonCommander",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "NortonCommander", targets: ["NortonCommander"])
    ],
    targets: [
        .executableTarget(
            name: "NortonCommander",
            dependencies: []
        ),
        .testTarget(
            name: "NortonCommanderTests",
            dependencies: ["NortonCommander"]
        )
    ]
)
