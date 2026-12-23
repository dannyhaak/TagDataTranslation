#!/bin/sh
# runs the engine test on the connected android device or emulator
set -eu
dir=/data/local/tmp/tdt
adb shell mkdir -p "$dir"
adb push sdk/flutter/tag_data_translation/android/src/main/jniLibs/x86_64/libtagdatatranslation.so "$dir/"
adb push engine_test/libengine_test.so engine_test/classes.dex "$dir/"
adb shell "CLASSPATH=$dir/classes.dex app_process $dir EngineTest $dir" && exit 0
adb logcat -d -t 200 | grep -iE "DOTNET|DEBUG|libc|linker|EngineTest|AndroidRuntime" || true
exit 1
