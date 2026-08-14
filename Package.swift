// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DiskCleaner",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "DiskCleaner", targets: ["DiskCleaner"])
    ],
    targets: [
        .executableTarget(
            name: "DiskCleaner",
            path: "Sources/DiskCleaner",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "DiskCleanerTests",
            dependencies: ["DiskCleaner"]
        )
    ]
)
