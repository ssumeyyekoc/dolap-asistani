#!/bin/bash
# Sanal Dolabım mobil projesini kurar: boş bir .NET MAUI projesi üretir,
# bizim ekranlarımızı üstüne koyar, uygulama adını ayarlar ve gerekli
# bağlantı izinlerini ekler.
# Kullanım (depo klasöründeyken):  bash mobil-kur.sh
set -e
cd "$(dirname "$0")"

echo "dotnet sürümü: $(dotnet --version)"

if ! dotnet workload list | grep -q maui; then
  echo ""
  echo "MAUI kurulu değil. Önce şunu çalıştır, sonra bu betiği yeniden çalıştır:"
  echo "  sudo dotnet workload install maui"
  exit 1
fi

rm -rf .maui-gecici
dotnet new maui -n DolapApp -o .maui-gecici

# Şablon dosyalarını kopyala; bizim dosyalarımız (AppShell, Views...) ezilmez
cp -Rn .maui-gecici/. DolapApp/
rm -rf .maui-gecici

# Telefonun ana ekranında görünen ad (şablon bunu "DolapApp" yapar)
PROJE=DolapApp/DolapApp.csproj
if [ -f "$PROJE" ]; then
  perl -pi -e 's#<ApplicationTitle>.*?</ApplicationTitle>#<ApplicationTitle>Sanal Dolabım</ApplicationTitle>#' "$PROJE"
fi

# iOS ve Mac: yerel (http) API'ye bağlanmaya izin ver
for PLIST in DolapApp/Platforms/iOS/Info.plist DolapApp/Platforms/MacCatalyst/Info.plist; do
  if [ -f "$PLIST" ] && ! grep -q NSAllowsLocalNetworking "$PLIST"; then
    perl -0pi -e 's#</dict>\s*</plist>#\t<key>NSAppTransportSecurity</key>\n\t<dict>\n\t\t<key>NSAllowsLocalNetworking</key>\n\t\t<true/>\n\t</dict>\n</dict>\n</plist>#' "$PLIST"
  fi
done

# Android: http API'ye bağlanmaya izin ver
MANIFEST=DolapApp/Platforms/Android/AndroidManifest.xml
if [ -f "$MANIFEST" ] && ! grep -q usesCleartextTraffic "$MANIFEST"; then
  perl -pi -e 's/<application /<application android:usesCleartextTraffic="true" /' "$MANIFEST"
fi

echo ""
echo "Tamam. Mobil proje hazır: DolapApp klasörü."
echo "Şimdi DolapApp klasörünü VS Code ile aç ve \"My Mac (Mac Catalyst)\" hedefiyle çalıştır."
