#!/usr/bin/env bash
# Memasang PY-Speak ke iPhone-mu sendiri dari Mac, dengan Apple ID gratis.
# Pemasangan berlaku 7 hari; jalankan lagi untuk memperpanjang. Data di iPhone tetap ada.
set -euo pipefail
cd "$(dirname "$0")"
VER=3.50.4
SDK="$HOME/.pyspeak-flutter"

xcodebuild -version >/dev/null 2>&1 || {
  echo "Pasang Xcode dari App Store dan buka sekali. Kalau sudah ada, jalankan:"
  echo "  sudo xcode-select -s /Applications/Xcode.app"
  exit 1
}
if [ ! -x "$SDK/bin/flutter" ]; then
  echo "Mengunduh Flutter $VER ke $SDK (sekali saja, beberapa menit)..."
  git clone -q --depth 1 -b "$VER" https://github.com/flutter/flutter "$SDK"
fi
export PATH="$SDK/bin:$PATH"
flutter pub get

if ! grep -q "DEVELOPMENT_TEAM = [A-Z0-9]" ios/Runner.xcodeproj/project.pbxproj; then
  echo
  echo "Xcode akan terbuka. Lakukan sekali saja:"
  echo "  1. Klik Runner (ikon biru) di kiri, lalu tab Signing & Capabilities."
  echo "  2. Pada Team, pilih Apple ID-mu (Add an Account bila belum ada)."
  echo "  3. Tunggu sampai tidak ada galat merah, lalu tutup Xcode."
  open ios/Runner.xcworkspace
  read -r -p "Tekan Enter kalau sudah... "
fi

echo "Sambungkan iPhone dengan kabel, buka kuncinya, dan ketuk Trust."
read -r -p "Tekan Enter kalau sudah... "
ID=$(flutter devices --machine | python3 -c "import json,sys; l=[d['id'] for d in json.load(sys.stdin) if d.get('targetPlatform')=='ios' and not d.get('emulator')]; print(l[0] if l else '')")
[ -n "$ID" ] || { echo "iPhone belum terdeteksi. Nyalakan Settings > Privacy & Security > Developer Mode di iPhone, lalu ulangi."; exit 1; }
flutter build ios --release
flutter install --release -d "$ID"
echo
echo "Selesai. Kalau iPhone menolak membukanya: Settings > General > VPN & Device Management > Trust."
