# EcoHunt AR

EcoHunt AR is a hybrid educational AR-style game prototype built with Flutter. It's a hackathon-ready demo that simulates a treasure-hunt of real-world stations unlocked by QR codes.

Features
- Two player levels: Green Cadet (15–18) and Eco Engineer (19–25).
- Shared preferences to save the selected level.
- Mission Map, QR Scanner (mobile_scanner), three challenge screens, and final results.
- Demo Unlock buttons on the QR screen for easy testing.

How to run
1. Install Flutter SDK (stable channel).
2. From repository root run:

```bash
flutter pub get
flutter run
```

QR values for testing
- recycling
- climate
- magnetism

Game rules / summary
- Station 1 (Recycling): Drag-and-drop sorting. Cadet: 4 bins. Engineer: 7 bins with explanations.
- Station 2 (Climate): Cadet chooses between simple options. Engineer allocates budget points to solutions with costs and sustainability values.
- Station 3 (Magnetism): Cadet: short quiz on attraction/repulsion. Engineer: 5-question quiz covering magnetic fields and electromagnets.
- Final result aggregates the three challenge scores and categorizes planet health:
  - 0–40: Planet in danger
  - 41–70: Planet recovering
  - 71–100: Planet saved

Hackathon pitch
EcoHunt AR blends physical interaction (QR stations) with engaging on-device science challenges. It's built for quick demos: beautiful UI, instant demo-unlock paths, and clear scoring to show impact. It can be extended with real AR overlays, multiplayer scoreboards, and analytics.

Run on a mobile device

1. If you haven't created platform folders yet (you only have `lib/` and `pubspec.yaml`), run this once in the project root to generate Android/iOS scaffolding:

```bash
flutter create .
```

2. Android (recommended quick path):
- Enable Developer Options and USB Debugging on your Android phone.
- Connect via USB (or set up `adb connect <ip>` for wireless).
- Confirm the device is seen:

```bash
flutter devices
```

- Run the app on your phone:

```bash
flutter run -d <device-id>
```

- Ensure the Android manifest contains camera permission (needed for QR scanning). Edit `android/app/src/main/AndroidManifest.xml` and add near the top inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

3. iOS (macOS required):
- Connect your iPhone and trust the computer. Open the project in Xcode (`open ios/Runner.xcworkspace`) and set a valid signing team.
- Ensure the following key exists in `ios/Runner/Info.plist` to allow camera access:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for QR code scanning in EcoHunt AR.</string>
```

- Run:

```bash
flutter run -d <device-id>
```

Notes
- `mobile_scanner` will prompt for camera permission at runtime; the manifest/plist entries are required so OSes can show a permission prompt with a meaningful reason.
- If scanning is hard to test, use the Demo Unlock buttons on the QR screen to open each station manually.
- If you hit build errors after `flutter create .`, run `flutter pub get` again and re-run `flutter run`.

