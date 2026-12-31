#!/bin/bash
# Builds GMPDF on a Mac: bash tools/mac/build.sh mac|ios|android ...
#   mac: libGMPDF.dylib    ios: GMPDF.xcframework and pdfium.xcframework (needs the pdfium ios builds in PDFIUM_IOS)
#   android: libGMPDF.so for each ABI (needs ANDROID_NDK_HOME)
cd "$(dirname "$0")/../../source/GMPDF_gml/extensions/GMPDF/source" || exit 1
export PATH="$HOME/tools/bin:$PATH"
T=$(mktemp -d)
for w in "$@"; do
  echo "== $w"
  case $w in
    mac)
      P=$(grep -o '"macos[a-z0-9-]*release"' CMakePresets.json | tr -d '"' | grep -v xcframework | sort -u | head -1)
      { cmake --preset "$P" && cmake --build --preset "$P"; } > "$T/log" 2>&1 || grep -E "error|FAILED" "$T/log" | head -20
      ls -l ../libGMPDF.dylib && lipo -info ../libGMPDF.dylib && otool -L ../libGMPDF.dylib | tail -n +2 ;;
    ios)
      [ -f ../../../../../tools/mac/patch_ios_min.pl ] && perl ../../../../../tools/mac/patch_ios_min.pl
      { cmake --preset ios-xcframework-native-release && cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework; } > "$T/log" 2>&1 || grep -E "error:|FAILED|Undefined" "$T/log" | head -20
      ls ../iOSSourceFromMac
      # PDFium for the phone and for the simulator as one framework
      for p in device-arm64 simulator-arm64 simulator-x64; do
        F="$T/$p/pdfium.framework"; mkdir -p "$F"
        cp "$PDFIUM_IOS/ios-$p/lib/libpdfium.dylib" "$F/pdfium"
        install_name_tool -id @rpath/pdfium.framework/pdfium "$F/pdfium" 2>/dev/null
        MIN=$(otool -l "$F/pdfium" | awk '/minos/{print $2; exit}')
        cat > "$F/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>pdfium</string><key>CFBundleIdentifier</key><string>org.pdfium.pdfium</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string><key>CFBundleName</key><string>pdfium</string>
<key>CFBundlePackageType</key><string>FMWK</string><key>CFBundleShortVersionString</key><string>162.0.8244</string>
<key>CFBundleVersion</key><string>8244</string><key>MinimumOSVersion</key><string>$MIN</string>
</dict></plist>
PLIST
        echo "$p needs iOS $MIN"
      done
      lipo -create "$T/simulator-arm64/pdfium.framework/pdfium" "$T/simulator-x64/pdfium.framework/pdfium" -output "$T/both" && mv "$T/both" "$T/simulator-arm64/pdfium.framework/pdfium"
      rm -rf ../iOSSourceFromMac/pdfium.xcframework ../iOSSourceFromMac/pdfium.zip
      xcodebuild -create-xcframework -framework "$T/device-arm64/pdfium.framework" -framework "$T/simulator-arm64/pdfium.framework" -output ../iOSSourceFromMac/pdfium.xcframework | tail -1
      (cd ../iOSSourceFromMac && zip -qry pdfium.zip pdfium.xcframework)
      ls -l ../iOSSourceFromMac ;;
    android)
      for a in arm64-v8a armeabi-v7a x86_64; do
        { cmake --preset "android-$a-release" && cmake --build --preset "android-$a-release" -j 4; } > "$T/log" 2>&1 || grep -E "error|FAILED" "$T/log" | head -20
        ls -l "../AndroidSource/libs/$a/"
      done ;;
  esac
  rm -rf out
done
rm -rf "$T"
