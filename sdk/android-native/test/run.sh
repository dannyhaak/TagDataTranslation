#!/bin/sh
# runs the engine test on the connected android device or emulator
set -eu
dir=/data/local/tmp/tdt
adb shell mkdir -p "$dir"
adb push sdk/flutter/tag_data_translation/android/src/main/jniLibs/x86_64/libtagdatatranslation.so "$dir/"
adb push engine_test "$dir/"
adb shell "cd $dir && chmod +x engine_test && ./engine_test ./libtagdatatranslation.so"
