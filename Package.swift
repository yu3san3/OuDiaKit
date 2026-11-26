// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "OuDiaKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "OuDiaFileFormat",
            targets: [
                "OuDiaFileFormat",
                "OuDiaTree",
            ]
        ),
    ],
    targets: [
        .target(name: "OuDiaTree"),
        .target(
            name: "OuDiaFileFormat",
            dependencies: ["OuDiaTree"]
        ),
        .testTarget(
            name: "OuDiaTreeTests",
            dependencies: ["OuDiaTree"]
        ),
        .testTarget(
            name: "OuDiaFileFormatTests",
            dependencies: ["OuDiaFileFormat"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
