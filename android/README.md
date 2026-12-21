# OpenTH for Android

An Android build of OpenTH: the same engine and Lua game as the desktop
versions, packed as an app. Players bring their own Theme Hospital files.

## How it fits together

- `app/src/main/java/org/libsdl/app/` - SDL 3.4.10's own Java activity
  (from SDL's `android-project`, zlib licence). Keep it at the SDL version
  vcpkg builds (`ports/sdl3` at our vcpkg baseline).
- `app/src/main/java/org/openth/game/`
  - `LauncherActivity` - first screen. Unpacks the game's own files
    (`assets/game.zip`) into the app's files folder when the app is new or
    updated (`game.stamp`), asks once for the player's Theme Hospital folder
    (Android's folder picker; the files are copied into the app), writes
    `theme_hospital_install` into `config.txt` and starts the game.
  - `OpenTHActivity` - SDL's activity running `libmain.so` with
    `--interpreter=<files>/game/CorsixTH.lua`; `XDG_CONFIG_HOME` points the
    game's settings, saves and the rest into the app's files folder.
- `libmain.so` is the whole engine: `CorsixTH/CMakeLists.txt` makes the game a
  shared library on Android, with SDL3, SDL3_mixer, Lua, FreeType, FFmpeg,
  FluidSynth and LuaSocket linked in statically (LuaSocket preloaded in
  `main.cpp`).
- Touch: `CorsixTH/Lua/touch.lua` (tap, long press = right click, drag the
  map, pinch to zoom). Room building without dragging: quick rooms
  (`dialogs/room_size.lua`), on by default only on Android
  (config `quick_rooms_on`).

## Building

Tools: Android SDK with `platforms/android-35`, `build-tools/36.0.0`,
`ndk/29.0.14206865`, `cmake/3.31.6`; a JDK 17 or newer; vcpkg at the baseline
in `../vcpkg-configuration.json`.

1. Libraries, once per ABI (release only, `deps/triplets`):

       cd android/deps
       vcpkg install --triplet arm64-android --overlay-triplets=triplets \
         --x-install-root=<installed>/arm64-android
       (x64-android too for the emulator)

   `deps/vcpkg-configuration.json` uses a newer CorsixTH registry baseline
   than the desktop build: FFmpeg 8.1.1#1 at the desktop baseline is gone
   from the registry's history.

2. Engine and game files:

       ANDROID_HOME=<sdk> VCPKG_ROOT=<vcpkg> VCPKG_INSTALLED=<installed> \
       BUILD_ROOT=<scratch> android/build-native.sh arm64-v8a x86_64

   This puts `app/libs/<abi>/libmain.so` and `app/build/game-assets/game.zip`
   in place.

3. The app: `cd android && ./gradlew assembleDebug` (or `assembleRelease`
   with the signing key). The APK is in `app/build/outputs/apk/`.

## Release signing

Players get APKs from `assembleRelease`, signed with OpenTH's release key
(certificate `CN=OpenTH, O=OpenTH`, RSA 4096, made 2026-12-20, valid 50
years). Like the game pack key it stays on Jan's computers, never in the
repository or on a server: `~/.openth/android-release.jks` and the
properties file `~/.openth/android-signing.properties` next to it
(`storeFile`, `storePassword`, `keyAlias`, `keyPassword`;
`OPENTH_ANDROID_SIGNING` may name another place). Without it a release
build comes out unsigned.

Android installs an update only over an app signed with the same key, so
every APK from now on needs this one: losing it means everybody reinstalls
(and loses their saved games). Keep a copy of both files on Jan's second
computer. A phone with an APK signed otherwise (a debug build) has to
uninstall it before the first release APK.

## Testing

An emulator image (`system-images/android-35/google_apis/x86_64`) needs the
x86_64 ABI built. `adb install -r app/build/outputs/apk/debug/app-debug.apk`;
the game's log is `adb logcat -s SDL OpenTH`.
