#!/usr/bin/env bash
# Builds the OpenTH engine for Android (libmain.so) for one ABI and packs the
# game's own files (Lua, graphics, levels, fonts, sound font, LuaSocket's Lua
# part) into app/build/game-assets/game.zip for Gradle. See android/README.md.
#
# Usage: android/build-native.sh <abi> [<abi> ...]   (arm64-v8a, x86_64)
# Needs: ANDROID_HOME (SDK with ndk/<NDK_VERSION> and cmake/3.31.6),
#        VCPKG_ROOT and VCPKG_INSTALLED (a folder with one vcpkg install root
#        per triplet, VCPKG_INSTALLED/<triplet>: manifest mode keeps one
#        triplet per root), BUILD_ROOT (scratch folder).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
: "${ANDROID_HOME:?set ANDROID_HOME}"
: "${VCPKG_ROOT:?set VCPKG_ROOT}"
: "${VCPKG_INSTALLED:?set VCPKG_INSTALLED}"
: "${BUILD_ROOT:?set BUILD_ROOT}"
NDK_VERSION=${NDK_VERSION:-29.0.14206865}
ndk="$ANDROID_HOME/ndk/$NDK_VERSION"
cmake_bin="$ANDROID_HOME/cmake/3.31.6/bin"
# The NDK has one folder here, named after the computer it runs on.
prebuilt=("$ndk"/toolchains/llvm/prebuilt/*)
api=28

for abi in "$@"; do
  case "$abi" in
    arm64-v8a) triplet=arm64-android ;;
    x86_64) triplet=x64-android ;;
    *) echo "unknown ABI $abi" >&2; exit 2 ;;
  esac
  build="$BUILD_ROOT/build-$abi"
  stage="$BUILD_ROOT/stage-$abi"
  "$cmake_bin/cmake" -G Ninja -S "$repo" -B "$build" \
    -DCMAKE_MAKE_PROGRAM="$cmake_bin/ninja" \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_TOOLCHAIN_FILE="$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" \
    -DVCPKG_CHAINLOAD_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" \
    -DVCPKG_TARGET_TRIPLET="$triplet" \
    -DVCPKG_MANIFEST_MODE=OFF \
    -DVCPKG_INSTALLED_DIR="$VCPKG_INSTALLED/$triplet" \
    -DANDROID_ABI="$abi" -DANDROID_PLATFORM="android-$api" -DANDROID_STL=c++_static \
    -DWITH_UPDATE_CHECK=OFF -DWITH_MIDI_DEVICE=OFF -DWITH_MOVIES=ON \
    -DFETCH_SOUNDFONT=ON -DFETCH_UNICODE_FONT=ON \
    -DCMAKE_INSTALL_PREFIX="$stage"
  "$cmake_bin/cmake" --build "$build"
  rm -rf "$stage"
  "$cmake_bin/cmake" --install "$build"
  mkdir -p "$here/app/libs/$abi"
  "${prebuilt[0]}/bin/llvm-strip" --strip-debug \
    -o "$here/app/libs/$abi/libmain.so" "$stage/lib/libmain.so"
  ls -l "$here/app/libs/$abi/libmain.so"
done

# The game's files are the same for every ABI: pack them once, from the last one.
data="$stage/share/corsix-th"
lua_share="$VCPKG_INSTALLED/$triplet/$triplet/share/lua"
if [ -d "$lua_share" ]; then
  cp -r "$lua_share/." "$data/"
fi
assets="$here/app/build/game-assets"
mkdir -p "$assets"
rm -f "$assets/game.zip"
python - "$data" "$assets/game.zip" <<'EOF'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(src):
        for f in sorted(files):
            p = os.path.join(root, f)
            z.write(p, os.path.relpath(p, src).replace(os.sep, "/"))
EOF
# The launcher unpacks game.zip again whenever this stamp changes.
( cd "$repo" && git rev-parse --short=12 HEAD && date -u +%Y%m%d%H%M%S ) | tr '\n' ' ' > "$assets/game.stamp"
ls -l "$assets"
