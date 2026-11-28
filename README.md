# Color Fun 🎨 — Apple Watch Kids Coloring Game

[![Build & Test watchOS App](https://github.com/wichopy/WatchColorFun/actions/workflows/ci.yml/badge.svg)](https://github.com/wichopy/WatchColorFun/actions/workflows/ci.yml)

A kid-friendly **watchOS SwiftUI** coloring book game where kids can color cheerful drawings using **either their finger (tap or drag)** or the **Apple Watch Digital Crown ("wheel")**!

## Features

- **Finger Painting (Tap & Drag)**: Tap any shape to fill it instantly, or drag your finger across the screen to paint inside the lines effortlessly.
- **Digital Crown ("Wheel") Coloring**:
  - **Fill Mode (default)**: Turn the Digital Crown to pour paint smoothly from the bottom up into the highlighted shape — once full, it pops with sparkles and haptics and automatically moves to the next shape! Spin backward to drain or step back.
  - **Color Mode**: Tap the `Fill / Color` pill to switch the wheel into a color picker that cycles through all crayons while you paint with your finger.
- **8 Kid-Friendly Preset Drawings**:
  1. 🦕 Happy Dino
  2. 🚀 Space Rocket
  3. 🌈 Sunny Rainbow
  4. 🦋 Butterfly
  5. 🍦 Ice Cream
  6. 🐠 Happy Fish
  7. 🚗 Super Car
  8. 🏰 Magic Castle
- **Kid-Friendly Palette**: 12 bright crayons, a **Magic Rainbow** wand (auto-picks joyful colors for every shape), and an **Eraser**.
- **Celebrations & Auto-Save**: Confetti burst + haptic cheer when a picture is finished, Undo & kid-safe Start Over, and automatic local saving between sessions.

## Running in Xcode

1. Open `WatchColorFun.xcodeproj` in **Xcode 16+**.
2. Select the **WatchColorFun** scheme and choose an Apple Watch Simulator (e.g., Apple Watch Series 10 / Ultra 2) or your paired Apple Watch.
3. Press **Run (`⌘R`)**.
   - In the Apple Watch Simulator, scroll your trackpad or mouse wheel to turn the **Digital Crown**, and click or click-and-drag on the watch face to color with your finger!

## Running Core Engine Tests

```bash
swift test
```

## Regenerating the Xcode Project

If you modify `project.yml`, regenerate the Xcode project with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
xcodegen generate
```

## Deploying to TestFlight (GitHub Actions)

This repository includes `.github/workflows/testflight.yml` to build, sign, and upload the Apple Watch app directly to TestFlight without needing Xcode locally:

1. Register `com.wichopy.watchcolorfun` (or your preferred Bundle ID) in **Apple Developer Portal** and create the app record in **App Store Connect**.
2. Add these repository secrets under **Settings → Secrets and variables → Actions**:
   - `APPLE_TEAM_ID` — 10-character Apple Developer Team ID
   - `APPSTORE_ISSUER_ID` — App Store Connect API Issuer ID
   - `APPSTORE_KEY_ID` — App Store Connect API Key ID
   - `APPSTORE_PRIVATE_KEY` — Full contents of the downloaded `.p8` key file
   - `DIST_CERT_BASE64` — Base64-encoded Apple Distribution `.p12` certificate
   - `DIST_CERT_PASSWORD` — Password for the `.p12` certificate
   - `PROVISION_PROFILE_BASE64` — Base64-encoded App Store Connect `.mobileprovision` profile
3. Trigger a TestFlight build via **Actions → Deploy to TestFlight → Run workflow** (or push a version tag like `v1.0.0`).
4. Install **Color Fun** via the **TestFlight** app on your iPhone (with **Show App on Apple Watch** enabled).
