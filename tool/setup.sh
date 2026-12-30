#!/usr/bin/env bash
# Crée les dossiers android/ et ios/ puis applique la configuration WAMI.
# À lancer une fois, à la racine du projet : bash tool/setup.sh
set -euo pipefail

ORG="${WAMI_ORG:-bj.wami}"   # À valider : identifiant de l'app sur les stores (bj.wami.client)

if [ ! -d android ] || [ ! -d ios ]; then
  flutter create . --org "$ORG" --project-name wami_client --platforms android,ios
  rm -f test/widget_test.dart
fi

cp platform/android/AndroidManifest.xml android/app/src/main/AndroidManifest.xml

# Écran de démarrage WAMI (remplace le logo Flutter) : couleurs, W vectoriel, thèmes.
cp -R platform/android/res/. android/app/src/main/res/

# Android : minSdk au moins 23 (flutter_secure_storage), sans jamais l'abaisser.
if [ -f android/app/build.gradle.kts ]; then
  sed -i.bak -E 's/minSdk = flutter\.minSdkVersion/minSdk = maxOf(23, flutter.minSdkVersion)/' android/app/build.gradle.kts && rm -f android/app/build.gradle.kts.bak
elif [ -f android/app/build.gradle ]; then
  sed -i.bak -E 's/minSdkVersion flutter\.minSdkVersion/minSdkVersion Math.max(23, flutter.minSdkVersion)/' android/app/build.gradle && rm -f android/app/build.gradle.bak
fi

# iOS : clés Info.plist (fusion avec PlistBuddy sur macOS).
PLIST=ios/Runner/Info.plist
if command -v /usr/libexec/PlistBuddy >/dev/null 2>&1; then
  pb() { /usr/libexec/PlistBuddy -c "$1" "$PLIST" 2>/dev/null || true; }
  pb "Set :CFBundleDisplayName WAMI"
  pb "Delete :NSLocationWhenInUseUsageDescription"
  pb "Add :NSLocationWhenInUseUsageDescription string WAMI utilise votre position pour vous montrer les sorties autour de vous et pour que le chauffeur vous trouve. Elle n’est jamais affichée sur vos publications."
  pb "Delete :CFBundleDevelopmentRegion"
  pb "Add :CFBundleDevelopmentRegion string fr"
  pb "Delete :UISupportedInterfaceOrientations"
  pb "Add :UISupportedInterfaceOrientations array"
  pb "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait"
  # iOS 13 minimum pour flutter_secure_storage et geolocator.
  sed -i '' -E "s/^# platform :ios.*/platform :ios, '13.0'/" ios/Podfile 2>/dev/null || true
else
  echo "macOS absent : ajoutez à la main les clés de platform/ios/Info.plist.keys.xml dans $PLIST"
fi

flutter pub get
echo "Prêt. Lancez : flutter run"
