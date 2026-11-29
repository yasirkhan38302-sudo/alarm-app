#!/usr/bin/env bash
set -e

mkdir -p www
cp index.html www/index.html

npm install
npx cap add android

RES=android/app/src/main/res
mkdir -p $RES/raw

# make a 30-second beep sound for the alarm notification
python3 - <<'PY'
import wave, struct, math
sr = 22050
fr = []
def tone(f, d, v=0.9):
    n = int(sr * d)
    for i in range(n):
        e = min(1, i / (sr * 0.01), (n - i) / (sr * 0.02))
        fr.append(int(32767 * v * e * math.sin(2 * math.pi * f * i / sr)))
def sil(d):
    fr.extend([0] * int(sr * d))
for _ in range(17):
    for _ in range(4):
        tone(1000, 0.14)
        sil(0.08)
    sil(0.9)
w = wave.open("android/app/src/main/res/raw/alarm_beep.wav", "wb")
w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
w.writeframes(b"".join(struct.pack("<h", x) for x in fr))
w.close()
PY

M=android/app/src/main/AndroidManifest.xml
PERMS='<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/><uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/><uses-permission android:name="android.permission.USE_EXACT_ALARM"/><uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/><uses-permission android:name="android.permission.VIBRATE"/><uses-permission android:name="android.permission.WAKE_LOCK"/>'
sed -i "s|</manifest>|${PERMS}</manifest>|" $M
sed -i 's|android:launchMode="singleTask"|android:launchMode="singleTask" android:showWhenLocked="true" android:turnScreenOn="true"|' $M

npx cap sync android

cd android
chmod +x gradlew
./gradlew assembleDebug
