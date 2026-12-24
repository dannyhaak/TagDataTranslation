#!/bin/sh
# installs the app on the connected emulator, starts it and waits for the results
# usage: test.sh app-release.apk
set -eu
adb install -r "$1"
adb logcat -c
adb shell am start -W -n nl.mimasu.tdt.check/.CheckActivity
for _ in $(seq 1 60); do
    if adb logcat -d -s TdtCheck:I | grep -q "RESULT"; then
        break
    fi
    sleep 2
done
adb logcat -d -s TdtCheck:I
if adb logcat -d -s TdtCheck:I | grep -q "RESULT passed"; then
    exit 0
fi
echo "ERROR: the checks did not pass"
adb logcat -d -t 400 | grep -iE "TagDataTranslation|DOTNET|DEBUG|libc|linker|AndroidRuntime" || true
exit 1
