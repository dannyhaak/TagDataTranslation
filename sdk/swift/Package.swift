// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TagDataTranslation",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "TagDataTranslation",
            targets: ["TagDataTranslation", "TagDataTranslationBinary"]
        )
    ],
    targets: [
        .target(
            name: "TagDataTranslation",
            dependencies: ["TagDataTranslationBinary"],
            path: "Sources/TagDataTranslation",
            exclude: ["include"],
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("icucore"),
                .linkedLibrary("z"),
                .linkedFramework("CoreFoundation"),
                .linkedFramework("CryptoKit"),
                .linkedFramework("Foundation"),
                .linkedFramework("GSS"),
                .linkedFramework("Network"),
                .linkedFramework("Security")
            ]
        ),
        .testTarget(
            name: "TagDataTranslationTests",
            dependencies: ["TagDataTranslation"]
        ),
        // The prebuilt XCFramework -- updated on each release
        .binaryTarget(
            name: "TagDataTranslationBinary",
            // TODO: Update URL and checksum for each release
            url: "https://github.com/dannyhaak/TagDataTranslation/releases/download/v4.0.1/TagDataTranslation.xcframework.zip",
            checksum: "018e762984fa39574887b795e77a11d4a4bde4cff0c6247b1552efefc1e2a2c4"
        )
    ]
)
