# Android Build Guide — Azarakhsh

## Prerequisites

- Godot 4.7.2 matching project version.
- Matching Godot Export Templates.
- Android SDK command-line tools / platform tools.
- Supported JDK version for the selected Godot Android export toolchain.
- Android device with USB debugging enabled for ADB-based installation.

Exact SDK, build-tools and JDK versions must be confirmed against the Godot 4.7.2 documentation and local editor configuration before qualification. Do not assume a machine is configured because environment variables exist.

## Local Validation

1. Open `project.godot` in Godot.
2. Confirm project import completes without parse errors.
3. Run the main scene.
4. Open Editor Settings > Export > Android and configure SDK/JDK paths.
5. Install matching export templates.
6. Create an Android export preset only after signing and package identity decisions are approved.
7. Export a debug APK and install it on the reference devices.

## ADB Checks

```powershell
adb version
adb devices -l
```

## Important

- Do not commit keystores, signing passwords, private keys or local SDK paths.
- Do not publish a release APK until package ID, versioning, signing and privacy requirements are reviewed.
- Android TV compatibility must be verified on actual TV hardware; successful phone export is insufficient.
