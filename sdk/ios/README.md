# TagDataTranslation iOS SDK

Native iOS framework for GS1 EPC Tag Data Translation, built with .NET NativeAOT.

## How it works

This project compiles the TagDataTranslation library to native code with NativeAOT. The build script adds the .NET
runtime to it and packs the result as an XCFramework, for devices and for the simulator. The Swift API is in `sdk/swift`.

## Building

```bash
# Build XCFramework (requires Mac with Xcode)
./scripts/build-xcframework.sh
```

## Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/dannyhaak/TagDataTranslation-Swift.git", from: "4.0.2")
]
```

Each release updates [TagDataTranslation-Swift](https://github.com/dannyhaak/TagDataTranslation-Swift) with
`scripts/publish-swift-package.sh`.

## Swift Usage

```swift
import TagDataTranslation

let engine = TDTEngine()
let binary = try TDTEngine.hexToBinary("30340242201d8840009efdf7")
let uri = try engine.translate(binary, to: "PURE_IDENTITY", params: "tagLength=96")
// urn:epc:id:sgtin:0037000.030241.10419703
```

## License

Business Source License 1.1. Production use requires a commercial license -- contact tdt@mimasu.nl.
