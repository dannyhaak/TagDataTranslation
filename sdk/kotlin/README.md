# TagDataTranslation for Kotlin and Java

GS1 EPC Tag Data Translation for native Android apps. The package contains the engine as a native library, so the app needs no .NET runtime.

**Not released yet.** The package is built and tested on every pull request, but it is not in a registry.

## Usage

```kotlin
import nl.mimasu.tdt.TDTEngine

val engine = TDTEngine()

// decode EPC hex
val binary = engine.hexToBinary("30340242201d8840009efdf7")
val uri = engine.translate(binary, "tagLength=96", "PURE_IDENTITY")
// urn:epc:id:sgtin:0037000.030241.10419703
```

`translate` throws a `TranslationException` when the input cannot be translated. `tryTranslate` returns `null` instead. `hexToBinary` and `binaryToHex` throw an `IllegalArgumentException` for invalid characters.

The first translation loads the GS1 tables, so do not start it on the main thread.

## Requirements

- Android 7.0 (API 24) or later
- A 64-bit device (`arm64-v8a`), or an emulator with `x86_64`. The engine is not available for 32-bit devices.

## Structure

- `library`: the Kotlin class, the C code that connects it to the engine, and the Maven publication
- `consumer`: a separate app that installs the package and runs checks in an emulator

`.github/workflows/kotlin-package.yml` shows how to build both.

## License

Business Source License 1.1. Production use requires a commercial license -- contact tdt@mimasu.nl.
