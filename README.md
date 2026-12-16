# BLE Sensor Watch App

A Wear OS smartwatch app built with Flutter that finds taskit BLE sensor modules nearby and shows their live measurements right on your wrist. No phone and no pairing needed.

<p align="center">
  <img src="docs/screenshots/modulliste.png" width="220" alt="Module list">
  &nbsp;&nbsp;
  <img src="docs/screenshots/detailansicht.png" width="220" alt="Detail view">
  &nbsp;&nbsp;
  <img src="docs/screenshots/geraeteinfo.png" width="220" alt="Device info">
</p>

## Why

When you take measurements with a sensor module, you often need both hands. Reading the value on a smartphone means putting tools down, or asking a second person to read it out. This app puts the value on your wrist, so one person can measure hands-free.

## Features

- **Automatic scan on start:** finds nearby modules within seconds
- **Manufacturer filter:** only shows taskit modules (Company ID `0x017B`), other BLE devices are ignored
- **Live values with units:** temperature (°C) from RTD modules and current (mA) from loop modules
- **Sorted by signal strength:** the closest module is always at the top
- **Two modes:**
  - **Manual:** tap a module to open its detail view
  - **Auto:** hold the watch close to a module and its detail view opens by itself; move away and it closes again
- **Device info:** manufacturer and MAC address on demand
- **Watch-friendly UI:** designed for round displays, with a black background to save power on OLED screens

## How it works

The modules broadcast their data in **BLE advertising packets**, so the app never has to connect to them. That saves energy and lets several devices read the same module at the same time.

```
BLE module ──advertising──▶ flutter_blue_plus ──scan results──▶ BleScanner
                                                                  │   ▲
                                                           bytes  │   │  TaskitBleFrame
                                                                  ▼   │
                                                                 BleParser

BleScanner ──Stream<List<TaskitDevice>>──▶ ScanScreen / DeviceDetailScreen
```

**Proximity detection with hysteresis.** Auto mode uses the received signal strength (RSSI) to tell how close the watch is to a module. RSSI fluctuates even when nothing moves, so a single threshold would make the screen flicker. The app uses two thresholds instead:

| Event | Condition |
|---|---|
| Open detail view | RSSI ≥ −40 dBm |
| Close detail view | RSSI ≤ −70 dBm |
| In between | nothing changes |

After a detail view opens, that module is blocked from reopening until it has moved out of range again.

## Architecture

The code follows a simple three-layer structure:

| Layer | Folder | Classes |
|---|---|---|
| Presentation | `lib/screens/`, `lib/widgets/` | `ScanScreen`, `DeviceDetailScreen`, `DeviceTile` |
| Services | `lib/services/` | `BleScanner`, `BleParser`, `ProximityDetector` |
| Models | `lib/models/` | `TaskitBleFrame`, `TaskitDevice` |

Parsing and proximity logic have no UI dependencies, so they can be tested on their own.

## Tech stack

- [Flutter](https://flutter.dev) & Dart
- [flutter_blue_plus](https://pub.dev/packages/flutter_blue_plus) for BLE scanning
- Wear OS (tested on a Xiaomi Watch 2)

## Getting started

### Requirements

- Flutter SDK (Dart ^3.10)
- Android SDK
- A Wear OS watch (Android 11 or newer) with Bluetooth on

### Run the app

```bash
git clone <repository-url>
cd watch_demo
flutter pub get
flutter run
```

### Install on a watch over Wi-Fi

1. Enable **Developer options → Wireless debugging** on the watch.
2. Pair and connect:
   ```bash
   adb pair <ip>:<pairing-port>
   adb connect <ip>:<port>
   ```
3. Build and install the release APK:
   ```bash
   flutter build apk --release
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

