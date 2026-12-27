// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ecma-376-1",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ECMA 376-1", targets: ["ECMA 376-1"]),
        .library(name: "ECMA 376-1 Wordprocessing", targets: ["ECMA 376-1 Wordprocessing"]),
        .library(name: "ECMA 376-1 Spreadsheet", targets: ["ECMA 376-1 Spreadsheet"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ecma-376", branch: "main"),
        .package(url: "https://github.com/rule-codes/ecma-376-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-21320-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
    ],
    targets: [
        .target(
            name: "ECMA 376-1",
            dependencies: [
                .product(name: "ECMA 376", package: "ecma-376")
            ]
        ),
        .target(
            name: "ECMA 376-1 Wordprocessing",
            dependencies: [
                .target(name: "ECMA 376-1"),
                .product(name: "ECMA 376-2", package: "ecma-376-2"),
                .product(name: "W3C XML", package: "w3c-xml"),
            ]
        ),
        .testTarget(
            name: "ECMA 376-1 Wordprocessing Tests",
            dependencies: [
                .target(name: "ECMA 376-1 Wordprocessing"),
                .product(name: "ECMA 376-2", package: "ecma-376-2"),
                .product(name: "Byte", package: "byte"),
                .product(name: "ISO 21320-1", package: "iso-21320-1"),
                .product(name: "W3C XML", package: "w3c-xml"),
            ]
        ),
        .target(
            name: "ECMA 376-1 Spreadsheet",
            dependencies: [
                .target(name: "ECMA 376-1"),
                .product(name: "ECMA 376-2", package: "ecma-376-2"),
                .product(name: "W3C XML", package: "w3c-xml"),
            ]
        ),
        .testTarget(
            name: "ECMA 376-1 Spreadsheet Tests",
            dependencies: [
                .target(name: "ECMA 376-1 Spreadsheet"),
                .product(name: "ECMA 376-2", package: "ecma-376-2"),
                .product(name: "Byte", package: "byte"),
                .product(name: "ISO 21320-1", package: "iso-21320-1"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
