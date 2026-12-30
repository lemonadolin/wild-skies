# Wild Skies

A small 2D browser game about hunting birds with a bow and arrow. It also ships as an Android app.

![Wild Skies result screen](run-result.png)

## Downloads

- **Android APK:** [WildSkies.apk](WildSkies.apk) (about 280 KB, Android 7.0 and newer)
- **Web version:** open `index.html` through the local server (`npm start`) or host the three web files on any static host.

## How to play

A round lasts 60 seconds. You have 12 arrows. Hit as many birds as you can.

1. Aim with the mouse (or drag on a touch screen).
2. Hold to draw the bow. Release to shoot.
3. Hit streaks raise your combo and score.
4. The game pauses with the Pause button or the Back button on Android.

On a phone, the game shows touch controls: **AIM UP**, **AIM DOWN**, and **Hold to shoot**. Add `?touch=1` to the URL to force them on desktop.

| Bird | Points |
| --- | --- |
| Sparrow | 100 |
| Duck | 150 |
| Golden bird | 300 |

You also get a combo bonus for hits in a row. The best score is saved in the browser.

## Run the web version

Needs Node.js. There are no dependencies.

```bash
npm start
```

Then open http://localhost:3000 in a browser.

## Screenshots

| Start | Aiming |
| --- | --- |
| ![Start screen](run-start.png) | ![Aiming](run-aim.png) |
| **Hit** | **Result, 67% accuracy** |
| ![Hit](run-hit.png) | ![Result](run-result.png) |

The run screenshots come from a browser-only automated run with a temporary auto-aim helper. The game files were not changed. The result was 8 hits from 12 arrows (67%), best streak 7, score 3,250.

Earlier preview screenshots: [preview-menu.png](preview-menu.png), [preview-game.png](preview-game.png).

## Android app

The Android app is a no-dependency full-screen WebView shell around the same web game. It asks for no permissions and has no internet access.

- Package: `com.freebuff.wildskies`
- Version: 1.0.0
- Minimum Android: 7.0 (API 24), target API 34
- The first Back press pauses a running game. The next Back press exits.
- Portrait and landscape both work.

Build steps and details are in [android/README.md](android/README.md).

The APK is signed with the local release key in `android/keystore/wild-skies.jks`. Keep this key to sign future updates. The key is only for this hobby app.

> Note: the APK has been built and its signature, alignment and contents verified. It has not been installed or launched on a real Android device or emulator yet.

## Project layout

| Path | What it is |
| --- | --- |
| `index.html`, `styles.css`, `game.js` | The web game: 60-second round, 12 arrows, scoring, combo, pause, sound, best score |
| `server.js` | Small Node static server (`npm start`) |
| `WildSkies.apk` | Signed Android APK |
| `android/AndroidManifest.xml` | App manifest |
| `android/java/com/freebuff/wildskies/MainActivity.java` | WebView shell: loads the game, keeps files local, handles Back and pause, fullscreen |
| `android/res/` | Strings, colors, styles, launcher icons |
| `android/build.sh` | Builds the APK with portable JDK 17 and Android SDK build tools |
| `android/design/icon-source.jpg` | Source art for the app icon |
| `run-*.png`, `preview-*.png` | Screenshots |

## Tech

- Plain HTML, CSS and JavaScript. No libraries, no game engine.
- All art is drawn in JavaScript on a canvas. UI icons are handwritten SVG.
- Sounds are made at runtime with the Web Audio API.
- Java for the Android shell. The build uses `aapt2`, `javac`, `d8`, `zip`, `zipalign` and `apksigner`.
- The app icon came from an image generator, then was cropped and resized with ffmpeg.
