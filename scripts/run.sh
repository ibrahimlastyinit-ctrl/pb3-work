#!/usr/bin/env bash
set -x
adb wait-for-device
adb install-multiple -r apks/base.apk apks/split_config.arm64_v8a.apk apks/split_config.en.apk apks/split_config.xxhdpi.apk apks/split_gpdeku.apk apks/split_gpdeku.config.arm64_v8a.apk 2>&1 | tail -5
adb logcat -c
adb shell am start -n net.apex_designs.pb3/net.apex_designs.pb3.PaybackActivity
for i in 1 2 3 4 5 6; do
  sleep 45
  adb exec-out screencap -p > "shot$i.png"
  echo "shot$i $(stat -c%s shot$i.png)"
  adb shell dumpsys window 2>/dev/null | grep -i mCurrentFocus
  adb shell input tap 960 540
done
echo "--- proc ---"
adb shell ps -A 2>/dev/null | grep apex_designs
echo "--- crash log ---"
adb logcat -d 2>/dev/null | grep -iE "pb3|apex_designs|PaybackActivity|AndroidRuntime|DEBUG|tombstone|libpayback" | grep -v VkPhysicalDevice | tail -80
adb root
sleep 8
echo "--- dat ---"
adb shell find /data/data/net.apex_designs.pb3 /sdcard -name '*.dat' -o -name '*.sav' -o -name '*.cfg' 2>/dev/null | head -40
adb shell ls -la /data/data/net.apex_designs.pb3/files/ 2>&1
adb shell ls -la /data/data/net.apex_designs.pb3/shared_prefs/ 2>&1
adb shell tar -cf /sdcard/pb3data.tar /data/data/net.apex_designs.pb3 2>&1
adb pull /sdcard/pb3data.tar ./pb3data.tar
ls -la pb3data.tar
exit 0
