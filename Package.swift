// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "mkrd-swift-bigint",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "BigNumber", targets: ["BigNumber"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/integer", branch: "main")
    ],
    targets: [
        .target(
            name: "BigNumber",
            dependencies: [
                .product(name: "Integer", package: "integer")
            ]
        ),
        // The helpers that only the original's tests use.
        .target(
            name: "MGTools",
            dependencies: [
                .target(name: "BigNumber")
            ],
            path: "Tests/MGTools",
            exclude: ["Info.plist"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "MGToolsTests",
            dependencies: [
                .target(name: "MGTools")
            ],
            exclude: ["Info.plist"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "BigNumberTests",
            dependencies: [
                .target(name: "BigNumber"),
                .target(name: "MGTools"),
            ],
            exclude: ["Info.plist"],
            resources: [.copy("Resources")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

// The original's helpers build with the settings of its own manifest.
for target in package.targets where target.name == "MGTools" {
    target.swiftSettings = [.swiftLanguageMode(.v5)]
}
