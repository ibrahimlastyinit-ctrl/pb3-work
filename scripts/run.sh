#!/usr/bin/env bash
set -x
adb wait-for-device
echo "SDK=$(adb shell getprop ro.build.version.sdk)"
adb install-multiple -r apks/base.apk apks/split_config.arm64_v8a.apk apks/split_config.en.apk apks/split_config.xxhdpi.apk apks/split_gpdeku.apk apks/split_gpdeku.config.arm64_v8a.apk 2>&1 | tail -5
adb shell pm list packages 2>&1 | grep apex_designs
adb logcat -c
adb shell am start -W -n net.apex_designs.pb3/net.apex_designs.pb3.PaybackActivity 2>&1 | tail -8
sleep 60
adb exec-out screencap -p > shot1.png
echo "shot1 $(stat -c%s shot1.png)"
adb shell input tap 960 540
adb shell input tap 960 540
sleep 120
adb exec-out screencap -p > shot2.png
echo "shot2 $(stat -c%s shot2.png)"
echo "--- focus ---"
adb shell dumpsys window 2>/dev/null | grep -i mCurrentFocus
echo "--- app logcat ---"
adb logcat -d 2>/dev/null | grep -iE "pb3|apex_designs|GameActivity|vulkan|OpenSLES|AudioTrack" | grep -v VkPhysicalDevice | tail -60
adb shell input keyevent KEYCODE_BACK
sleep 15
adb shell input keyevent KEYCODE_BACK
sleep 10
adb exec-out screencap -p > shot3.png
adb root
sleep 8
echo "--- dat search ---"
adb shell find /data/data/net.apex_designs.pb3 /sdcard/Android/data/net.apex_designs.pb3 /data/media/0 -name "*.dat" 2>/dev/null | head -40
echo "--- files dir ---"
adb shell ls -la /data/data/net.apex_designs.pb3/files/ 2>&1
adb shell ls -la /data/data/net.apex_designs.pb3/no_backup/ 2>&1
adb shell ls -la /data/data/net.apex_designs.pb3/shared_prefs/ 2>&1
echo "--- tar ---"
adb shell tar -cf /sdcard/pb3data.tar /data/data/net.apex_designs.pb3 2>&1
adb pull /sdcard/pb3data.tar ./pb3data.tar
ls -la pb3data.tar shot*.png
exit 0
