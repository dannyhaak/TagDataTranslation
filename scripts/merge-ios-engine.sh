#!/bin/bash
set -euo pipefail

# Merge the NativeAOT static library with the .NET runtime into one library that apps can link as it is.
# Only the tdt_* functions stay visible, so the runtime cannot clash with other libraries in an app.
#
# Usage: ./scripts/merge-ios-engine.sh <publish folder> <linker platform> <sdk> <output folder>

PUBLISH_DIR="$1"
PLATFORM="$2"
SDK="$3"
OUTPUT_DIR="$4"
MIN_VERSION="${MIN_VERSION:-15.0}"

ENGINE="$PUBLISH_DIR/TagDataTranslation.iOS.a"
LIBRARIES=()
while IFS= read -r library; do
    [ -n "$library" ] && [ "$(basename "$library")" != "$(basename "$ENGINE")" ] && LIBRARIES+=("$library")
done < "$PUBLISH_DIR/native-libraries.txt"
printf '%s\n' "${LIBRARIES[@]}" | grep -q libRuntime || { echo "ERROR: no .NET runtime in native-libraries.txt"; exit 1; }

rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"
OBJECT="$OUTPUT_DIR/TagDataTranslation.o"
printf '_%s\n' tdt_translate tdt_try_translate tdt_hex_to_binary tdt_binary_to_hex tdt_free_string > "$OUTPUT_DIR/exports.txt"

xcrun --sdk "$SDK" ld -r -arch arm64 \
    -platform_version "$PLATFORM" "$MIN_VERSION" "$(xcrun --sdk "$SDK" --show-sdk-version)" \
    -syslibroot "$(xcrun --sdk "$SDK" --show-sdk-path)" \
    -exported_symbols_list "$OUTPUT_DIR/exports.txt" \
    -o "$OBJECT" -force_load "$ENGINE" "${LIBRARIES[@]}"
xcrun strip -S "$OBJECT"

if nm -u "$OBJECT" | grep -E '^_(Rh|SystemNative_|GlobalizationNative_|AppleCryptoNative_)'; then
    echo "ERROR: these .NET runtime functions are still missing"
    exit 1
fi

# not libTagDataTranslation.a: Swift uses that name for the package itself
xcrun libtool -static -o "$OUTPUT_DIR/libTagDataTranslationNative.a" "$OBJECT"
echo "Merged engine: $OUTPUT_DIR/libTagDataTranslationNative.a"
