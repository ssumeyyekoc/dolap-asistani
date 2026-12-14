#!/bin/bash
# Sanal Dolabım Flutter projesini kurar: Android ve iOS klasörlerini üretir,
# uygulamanın adını ve internet izinlerini ayarlar.
# Bizim dosyalarımız (lib, test, pubspec.yaml) ezilmez.
# Kullanım (depo klasöründeyken):  bash mobil/kur.sh
set -e
cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter kurulu değil. Önce Flutter'ı kur:"
  echo "  https://docs.flutter.dev/get-started/install"
  echo "Sonra bu betiği yeniden çalıştır."
  exit 1
fi

flutter --version

# Eksik platform dosyalarını üret (var olan dosyalara dokunmaz)
flutter create --org com.ssumeyyekoc --project-name sanal_dolabim --platforms=android,ios .

# Şablonun sayaç örneği testi bizim uygulamamıza uymaz, varsa sil
if [ -f test/widget_test.dart ] && grep -q "Counter increments" test/widget_test.dart; then
  rm test/widget_test.dart
fi

# Android: telefonda görünen ad ve internet izni (Play Store sürümü için şart)
MANIFEST=android/app/src/main/AndroidManifest.xml
perl -pi -e 's/android:label="[^"]*"/android:label="Sanal Dolabım"/' "$MANIFEST"
if ! grep -q "android.permission.INTERNET" "$MANIFEST"; then
  perl -0pi -e 's#(<manifest[^>]*>)#$1\n    <uses-permission android:name="android.permission.INTERNET"/>#' "$MANIFEST"
fi

# Android: geliştirirken bilgisayardaki http API'ye bağlanma izni (sadece deneme sürümünde)
DEBUG_MANIFEST=android/app/src/debug/AndroidManifest.xml
if [ -f "$DEBUG_MANIFEST" ] && ! grep -q usesCleartextTraffic "$DEBUG_MANIFEST"; then
  perl -0pi -e 's#</manifest>#    <application android:usesCleartextTraffic="true" />\n</manifest>#' "$DEBUG_MANIFEST"
fi

# iOS: telefonda görünen ad ve bilgisayardaki http API'ye bağlanma izni
PLIST=ios/Runner/Info.plist
if [ -f "$PLIST" ]; then
  perl -0pi -e 's#(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)#${1}Sanal Dolabım${2}#' "$PLIST"
  if ! grep -q NSAllowsLocalNetworking "$PLIST"; then
    perl -0pi -e 's#</dict>\s*</plist>#\t<key>NSAppTransportSecurity</key>\n\t<dict>\n\t\t<key>NSAllowsLocalNetworking</key>\n\t\t<true/>\n\t</dict>\n</dict>\n</plist>#' "$PLIST"
  fi
fi

flutter pub get

echo ""
echo "Tamam. Mobil proje hazır: mobil klasörü."
echo "1) Önce API'yi çalıştır:   cd DolapApi && dotnet run --urls http://localhost:5000"
echo "2) Sonra uygulamayı aç:    cd mobil && flutter run"
