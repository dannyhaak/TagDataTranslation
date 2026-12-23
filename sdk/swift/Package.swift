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
        // scripts/publish-swift-package.sh fills in the version and the checksum
        .binaryTarget(
            name: "TagDataTranslationBinary",
            url: "https://github.com/dannyhaak/TagDataTranslation/releases/download/vVERSION/TagDataTranslation.xcframework.zip",
            checksum: "CHECKSUM"
        )
    ]
)
