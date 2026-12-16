#!/usr/bin/env bash
set -x
adb wait-for-device
echo "SDK=$(adb shell getprop ro.build.version.sdk)"
echo "ABILIST=$(adb shell getprop ro.product.cpu.abilist)"
adb install-multiple -r apks/base.apk apks/split_config.arm64_v8a.apk apks/split_config.en.apk apks/split_config.xxhdpi.apk apks/split_gpdeku.apk apks/split_gpdeku.config.arm64_v8a.apk 2>&1 | tail -20
adb shell pm list packages 2>&1 | grep apex_designs && echo "INSTALL=ok" || echo "INSTALL=failed"
adb shell am start -W -n net.apex_designs.pb3/net.apex_designs.pb3.PaybackActivity 2>&1 | tail -15
sleep 240
echo "--- focus ---"
adb shell dumpsys window 2>/dev/null | grep -i mCurrentFocus
echo "--- proc ---"
adb shell ps -A 2>/dev/null | grep -i apex
echo "--- logcat ---"
adb logcat -d 2>/dev/null | grep -iE "apex|payback|vulkan|abort|FATAL|UnsatisfiedLink|dlopen|DEBUG|crash" | tail -150
adb root
sleep 8
echo "--- internal data ---"
adb shell ls -la /data/data/net.apex_designs.pb3/ 2>&1
adb shell ls -la /data/data/net.apex_designs.pb3/files/ 2>&1
echo "--- all files ---"
adb shell find /data/data/net.apex_designs.pb3 2>/dev/null | head -80
adb shell find /sdcard/Android/data/net.apex_designs.pb3 2>/dev/null | head -80
echo "--- tar ---"
adb shell tar -cf /sdcard/pb3data.tar /data/data/net.apex_designs.pb3 2>&1
adb pull /sdcard/pb3data.tar ./pb3data.tar
ls -la pb3data.tar
exit 0
