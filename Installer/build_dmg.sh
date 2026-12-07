#!/bin/zsh
# Builds a universal (Apple Silicon + Intel) Cakely.dmg for direct download.
set -e
cd "$(dirname "$0")"
ROOT=..
xcodebuild -project $ROOT/Prototype/CakelyPrototype.xcodeproj -scheme Cakely -configuration Release \
  -derivedDataPath $ROOT/Prototype/build-universal ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS="DIRECT_DISTRIBUTION" build -quiet
APP=$ROOT/Prototype/build-universal/Build/Products/Release/Cakely.app
python3 make_background.py
tiffutil -cathidpicheck background.png background@2x.png -out background.tiff
rm -f Cakely.dmg
${DMGBUILD:-dmgbuild} -s dmg_settings.py -D app="$APP" -D background=background.tiff \
  -D volicon="$APP/Contents/Resources/AppIcon.icns" "Cakely" Cakely.dmg
echo "Built $(pwd)/Cakely.dmg"
