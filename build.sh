#!/bin/bash
# Merakit PY-Speak tanpa Gradle. Perlu: aapt, dalvik-exchange, zipalign, apksigner, JDK (apt Debian/Ubuntu).
set -euo pipefail
cd "$(dirname "$0")"
JAR=${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}
V=$(tr -d ' \n' < VERSION); IFS=. read -r a b c <<< "$V"; KODE=$((a*10000+b*100+c))
sed -i -E "s/versionCode=\"[0-9]+\"/versionCode=\"$KODE\"/; s/versionName=\"[^\"]+\"/versionName=\"$V\"/" AndroidManifest.xml
rm -rf out && mkdir -p out/kelas out/gen
printf 'package id.periyadi.pyspeak;\nfinal class BuildInfo { static final String VERSI = "%s"; }\n' "$V" > out/gen/BuildInfo.java
aapt package -f -M AndroidManifest.xml -S res -A assets -I "$JAR" -0 arsc -0 woff2 -F out/a.apk
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -encoding UTF-8 -d out/kelas out/gen/BuildInfo.java java/id/periyadi/pyspeak/*.java 2> >(grep -vE 'warning|Picked up|^Note' >&2)
dalvik-exchange --dex --min-sdk-version=26 --output=out/classes.dex out/kelas 2> >(grep -v 'Picked up' >&2)
(cd out && aapt add a.apk classes.dex >/dev/null)
zipalign -p -f 4 out/a.apk out/b.apk
if [ -n "${PY_KEYSTORE:-}" ]; then KS="$PY_KEYSTORE"; export KP="$PY_SIGN_PASS"; APK="PY-Speak-$V.apk"
else KS=kunci-uji.p12; export KP=pyspeak-uji; APK="PY-Speak-$V-uji.apk"; fi
if [ -z "${PY_KEYSTORE:-}" ] && [ ! -f kunci-uji.p12 ]; then
  keytool -genkeypair -keystore kunci-uji.p12 -storetype PKCS12 -storepass pyspeak-uji -alias uji -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=PY-Speak Uji" 2>/dev/null
fi
apksigner sign --ks "$KS" --ks-pass env:KP --out "$APK" out/b.apk
apksigner verify --min-sdk-version 26 --print-certs "$APK" 2>/dev/null | head -2
rm -f "$APK.idsig"; ls -la "$APK"
