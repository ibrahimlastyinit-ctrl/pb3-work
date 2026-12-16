#!/usr/bin/env bash
set -x
adb wait-for-device
adb shell settings put secure immersive_mode_confirmations confirmed
adb install-multiple -r apks/base.apk apks/split_config.arm64_v8a.apk apks/split_config.en.apk apks/split_config.xxhdpi.apk apks/split_gpdeku.apk apks/split_gpdeku.config.arm64_v8a.apk 2>&1 | tail -5
adb shell wm size
adb shell wm density
adb shell getprop ro.build.version.sdk
adb logcat -c
adb shell am start -n net.apex_designs.pb3/net.apex_designs.pb3.PaybackActivity
sleep 30
echo "=== UI1 ==="
adb shell uiautomator dump /sdcard/ui1.xml >/dev/null 2>&1
adb shell cat /sdcard/ui1.xml
adb exec-out screencap -p > shotA.png
echo "shotA $(stat -c%s shotA.png)"
adb shell input keyevent 66
adb shell input tap 540 1200
sleep 12
echo "=== UI2 ==="
adb shell uiautomator dump /sdcard/ui2.xml >/dev/null 2>&1
adb shell cat /sdcard/ui2.xml
adb exec-out screencap -p > shotB.png
echo "shotB $(stat -c%s shotB.png)"
sleep 25
echo "=== UI3 ==="
adb shell uiautomator dump /sdcard/ui3.xml >/dev/null 2>&1
adb shell cat /sdcard/ui3.xml
adb exec-out screencap -p > shotC.png
echo "shotC $(stat -c%s shotC.png)"
echo "=== proc ==="
adb shell ps -A 2>/dev/null | grep apex_designs
echo "=== focus ==="
adb shell dumpsys window 2>/dev/null | grep -iE "mCurrentFocus|mFocusedApp"
adb logcat -d > full.txt 2>/dev/null
echo "=== logcat filtered ==="
grep -aiE "apex|pb3|Payback|AndroidRuntime|FATAL|Vulkan|shader|EGL|glsl|abort|SIGSEGV|signal 11" full.txt | grep -av VkPhysicalDevice | tail -150
echo "=== dat ==="
adb root
sleep 8
adb shell find /data/data/net.apex_designs.pb3 /sdcard -name '*.dat' -o -name '*.sav' 2>/dev/null | head -30
adb shell tar -cf /sdcard/pb3data.tar /data/data/net.apex_designs.pb3 2>&1
adb pull /sdcard/pb3data.tar ./pb3data.tar
ls -la pb3data.tar full.txt
exit 0
