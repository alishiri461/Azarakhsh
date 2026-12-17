# Sprint 0 — Foundation

## Objective

Establish the project structure, bootstrap loop, platform input abstraction, core gameplay state services, local persistence, mission lifecycle and focus-driven menu flow. Device-dependent qualification remains a separate acceptance gate.

## Repository-side implementation

- [x] PF-GH-01 Create repository scaffold.
- [x] PF-GH-02 Add Godot project configuration and bootstrap scenes.
- [x] PF-GH-03 Add keyboard/gamepad semantic mapping and mobile touch adapter.
- [x] PF-GH-04 Add player and vehicle greybox controllers with camera handoff.
- [x] PF-GH-05 Add bounded, versioned local save service with backup recovery.
- [x] PF-GH-06 Add data-driven mission definitions, manager and world trigger.
- [x] PF-GH-07 Add health, wallet and wanted-level state services.
- [x] PF-GH-08 Add HUD, greybox world, headless test runner and engineering documentation.
- [x] PF-GH-09 Add main menu, locale preference and pause/focus navigation flow.
- [x] PF-GH-10 Add vehicle transform/speed and occupancy persistence.
- [x] PF-GH-11 Add a basic hitscan combat loop and damageable training target.

## Environment and runtime qualification

- [ ] PF-01 Confirm Windows version and architecture.
- [ ] PF-02 Confirm Godot 4.7.2 executable and editor launch.
- [ ] PF-03 Confirm Git clone and clean working tree.
- [ ] PF-04 Confirm Java/JDK version.
- [ ] PF-05 Confirm Android SDK, platform-tools and build-tools.
- [ ] PF-06 Confirm matching Godot export templates.
- [ ] PF-07 Record reference phone model, Android version, RAM and GPU.
- [ ] PF-08 Record Android TV / Google TV model, Android version, RAM and GPU.
- [ ] PF-09 Import project and run main menu and gameplay bootstrap in editor.
- [ ] PF-10 Run headless foundation tests.
- [ ] PF-11 Export debug APK and install on both reference device classes.
- [ ] PF-12 Validate Touch and Gamepad/TV navigation baselines.
- [ ] PF-13 Record renderer and performance qualification results.

## Exit Criteria

- Project imports and main scene runs without errors.
- Headless tests pass on the target Godot version.
- Toolchain versions and paths are recorded.
- Debug APK installs and launches on reference phone and TV.
- Renderer decision is supported by device evidence, or explicitly remains provisional.
- Risks and blockers are documented.

## Current Status

Repository-side implementation is authored and committed. Source code, scenes and test runner have not been imported or executed in Godot. All environment and runtime acceptance criteria remain PENDING.
