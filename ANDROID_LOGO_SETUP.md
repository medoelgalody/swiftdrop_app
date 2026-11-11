# SwiftDrop Android Launcher Icon

## Status: complete

The SwiftDrop icon is generated, installed and verified on the emulator home
screen. The app manifest points at the generated resources.

## Source artwork

| File | Purpose |
|---|---|
| `assets/branding/swiftdrop_icon.svg` | Master vector icon (1024×1024) |
| `assets/branding/app_icon.png` | 1024×1024 raster export |
| `assets/branding/swiftdrop_foreground.svg` | Adaptive-icon foreground vector |
| `assets/branding/app_icon_foreground.png` | 432×432 transparent foreground |
| `assets/branding/swiftdrop_mark.png` | In-app mark used on the login screen |
| `swiftdrop_logo.svg` | Root copy of the master icon |

The mark is an orange navigation-pin shape containing a white pin/bolt.

## Generated Android resources

For each density (`mdpi` 48px, `hdpi` 72px, `xhdpi` 96px, `xxhdpi` 144px,
`xxxhdpi` 192px):

- `android/app/src/main/res/mipmap-*/ic_launcher.png`
- `android/app/src/main/res/mipmap-*/ic_launcher_round.png`
- `android/app/src/main/res/mipmap-*/ic_launcher_foreground.png`

Adaptive icon definitions:

- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`
- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml`

Background colour: `#C8450F` in
`android/app/src/main/res/values/colors.xml` (`ic_launcher_background`).

## Manifest

`android/app/src/main/AndroidManifest.xml` contains:

```xml
android:icon="@mipmap/ic_launcher"
android:roundIcon="@mipmap/ic_launcher_round"
android:label="SwiftDrop"
```

## Regenerating the icons

1. Edit `assets/branding/swiftdrop_icon.svg` (and the foreground SVG).
2. Export a 1024×1024 PNG and a 432×432 transparent foreground PNG.
3. Generate the density-specific legacy, round and foreground PNGs listed above.
   Android Studio's **Image Asset** wizard can do this, or any SVG/PNG resizer.
4. Rebuild and reinstall:

```powershell
flutter build apk --debug --dart-define-from-file=env/dev.json
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

The in-app login screen uses `assets/branding/swiftdrop_mark.png`; that asset is
registered in `pubspec.yaml`.
