# Aether — iOS Stargazing Viewfinder

A clean, modern, Gemini-inspired iPhone stargazing viewfinder powered by **CoreMotion**, **CoreLocation**, **SwiftUI Canvas**, and a built-in offline **Keplerian astronomy engine** (zero API keys or third-party dependencies required).

## Features
- **Real-Time Sensor Viewfinder:** Uses `CMMotionManager` (`.xTrueNorthZVertical` with automatic fallback to `.xMagneticNorthZVertical` and `.xArbitraryCorrectedZVertical`) + `CLLocationManager` GPS coordinates to project the live night sky onto your iPhone screen at 60 FPS.
- **Offline Astronomy Engine:** Real-time Keplerian positions for the **Sun, Moon (with phase illumination %), Mercury, Venus, Mars, Jupiter, Saturn (with rings), Uranus, and Neptune**, plus **65+ bright J2000 stars**, **14 constellations**, and **6 deep-sky objects** (Andromeda, Orion Nebula, Pleiades, Hercules Cluster, Lagoon Nebula, Large Magellanic Cloud).
- **Gemini-Inspired Minimalist UI:** Deep obsidian surfaces, frosted floating glass pills, precision spark reticle with haptic object lock, directional off-screen target guidance arrow, optional **Live Camera AR pass-through**, **Red Night-Vision mode**, and **Touch Explore + Pinch Zoom** fallback.

---

## Option 1: Build `.ipa` Automatically on GitHub (No Mac Required)
1. Create a new GitHub repository and push the contents of this folder to `main`.
2. Open the **Actions** tab in your GitHub repository.
3. Click **Build Aether IPA** → **Run workflow** (or wait for the automatic push build).
4. Once complete (~2 minutes), download the **`Aether-IPA`** artifact containing `Aether.ipa`.
5. Install `Aether.ipa` onto your iPhone using **AltStore**, **SideStore**, or **Sideloadly**.

## Option 2: Build & Run Directly in Xcode (macOS)
1. Install XcodeGen if you don't have it:
   ```bash
   brew install xcodegen
   ```
2. Generate the Xcode project:
   ```bash
   xcodegen generate
   ```
3. Open `Aether.xcodeproj` in Xcode, select your Apple ID under **Signing & Capabilities**, connect your iPhone, and press **Run (`Cmd + R`)**—or choose **Product → Archive** to export an `.ipa`.
