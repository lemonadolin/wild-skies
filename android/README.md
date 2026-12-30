# Wild Skies for Android

The Android app is a small full-screen WebView shell around the same game files as the web version.

## Build

Needs JDK 17 or newer, Android SDK Platform 34, Android SDK Build-Tools 34.0.0, and `zip`.

```bash
export JAVA_HOME=/path/to/jdk
export ANDROID_HOME=/path/to/android-sdk
bash android/build.sh
```

The signed APK is written to `WildSkies.apk` in the project root (and a copy to `dist/WildSkies.apk`).

## How it works

- `MainActivity.java` loads `index.html?touch=1` in a WebView.
- Game files are copied from the project root into `android/assets/www` during the build.
- A local request handler serves the files from `https://appassets.local`, so `localStorage` and WebAudio work as on the web.
- The app asks for no Android permissions and has no internet access.
- The first Back press pauses a running game. The next Back press leaves the app.
- `android/keystore/wild-skies.jks` signs the APK. Keep this file to sign future updates with the same key. The password is in `build.sh` and is only for this local app key.
- Package name: `com.freebuff.wildskies`. Minimum Android version: 7.0 (API 24).
