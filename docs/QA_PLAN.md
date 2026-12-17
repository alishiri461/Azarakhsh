# QA Plan — Azarakhsh

## Test Matrix

| Target | Primary Input | Required checks |
|---|---|---|
| Android Mobile | Touch | Install, launch, touch controls, lifecycle, performance, thermal, stability |
| Android TV / Google TV | Gamepad | Install, launch, focus/navigation, gameplay controls, resolution, performance |
| Android TV Remote | Remote | Menu navigation and simple interactions only |

## Qualification Stages

1. Editor import and project parse.
2. Desktop smoke test.
3. Android export-template and SDK validation.
4. APK installation and launch on a reference phone.
5. APK installation and launch on a reference Android TV device.
6. Input qualification per platform.
7. Performance, memory and thermal profiling.
8. Regression and release acceptance.

## Initial Performance Targets (Provisional)

- Target frame rate: 30 FPS.
- Mobile baseline resolution: 720p render target, subject to device testing.
- TV target: 1080p only if sustained performance permits.
- Stability run: 30 minutes.
- P95 frame time target: <= 50 ms.
- Memory growth and thermal behavior must be measured; no numeric pass is claimed before device baselines exist.

## Release Acceptance

- [ ] Installs and launches on reference Android phone.
- [ ] Installs and launches on reference Android TV / Google TV.
- [ ] Touch controls complete the core gameplay loop.
- [ ] Gamepad controls complete the core gameplay loop.
- [ ] TV Remote navigates menus and simple interactions.
- [ ] Five missions/activities are completable.
- [ ] Save/Load survives app restart.
- [ ] Core game works offline.
- [ ] Persian and English UI pass layout and font QA.
- [ ] No critical crash in the stability run.
- [ ] Performance, memory and thermal results are recorded.
- [ ] Regression suite passes.

## Evidence Policy

A checkbox is a tracking aid, not proof. Attach device model, OS version, build identifier, test steps, expected result, actual result, logs and capture evidence. Current status: NOT TESTED.
