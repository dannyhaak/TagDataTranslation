# TagDataTranslation for Swift

GS1 EPC Tag Data Translation for iOS and RAIN (UHF) RFID. It encodes and decodes SGTIN, SSCC, SGLN, GRAI and all other EPC schemes, including the TDS 2.3 '+' and '++' schemes with GS1 Digital Link URIs.

This repository only contains the Swift package. Each release of [TagDataTranslation](https://github.com/dannyhaak/TagDataTranslation) updates it automatically, so please report issues and send pull requests there.

## Installation

In Xcode, choose **File > Add Package Dependencies** and enter:

```
https://github.com/dannyhaak/TagDataTranslation-Swift
```

Or add it to your `Package.swift`:

```swift
.package(url: "https://github.com/dannyhaak/TagDataTranslation-Swift.git", from: "VERSION")
```

It needs iOS 15 or later. On a Mac with Apple silicon it also works in the simulator.

## Usage

```swift
import TagDataTranslation

let engine = TDTEngine()
let binary = try TDTEngine.hexToBinary("30340242201d8840009efdf7")
let uri = try engine.translate(binary, to: "PURE_IDENTITY", params: "tagLength=96")
// urn:epc:id:sgtin:0037000.030241.10419703
```

## License

Business Source License 1.1, see [LICENSE.md](LICENSE.md). Production use requires a commercial license, contact tdt@mimasu.nl.
