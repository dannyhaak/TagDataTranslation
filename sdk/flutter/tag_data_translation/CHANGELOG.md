## 4.1.0

- `binaryToHex` fills up incomplete values at the end, like the engine. It added the zeros in front, which gave a wrong hex value. Results of `translate` were not affected.
- `hexToBinary` and `binaryToHex` throw a `FormatException` for signs and spaces.
- The README explains how to use `flutter build ios --simulator`.

## 4.0.2

- iOS: the native library now contains the .NET runtime it needs. Apps could not be linked with the earlier versions.
- iOS: works in the simulator on Apple silicon.

## 4.0.1

- The native engine is now built from the same source as the package. Earlier versions, including 4.0.0, shipped the engine built for 3.0.0, so changes made since then were missing.
- Slow or busy devices get more time for the first translation. If it still takes too long, the error code is `TDTTimeout`.
- All engine changes since 3.0.0: https://github.com/dannyhaak/TagDataTranslation/blob/master/CHANGELOG.md

## 3.0.2

- AOT-safe JSON serialization (source-generated JsonSerializerContext)
- CI pipeline fixes

## 3.0.0

- Initial release
- dart:ffi bindings to NativeAOT-compiled TagDataTranslation library
- Supports all GS1 EPC schemes: SGTIN-96, SGTIN-198, SSCC-96, SGLN, GRAI, GIAI, GSRN, GDTI, SGCN
- TDS 2.3 '+' and '++' scheme support with GS1 Digital Link URIs
- Pure Dart `hexToBinary` and `binaryToHex` utilities
- iOS (arm64) and Android (arm64-v8a, x86_64) native libraries
