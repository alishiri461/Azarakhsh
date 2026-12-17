# Test Strategy

A small headless GDScript test runner is included; it does not require CI.

## Run automated foundation tests

From the repository root:

```powershell
godot --headless --path . --script res://tests/test_runner.gd
```

The runner covers:
- Mission definition validation.
- Mission start, objective progress and completion lifecycle.
- Save write/read round-trip.
- Malformed JSON rejection.

## Manual runtime smoke test

- [ ] Project imports in the target Godot editor without parse errors.
- [ ] Bootstrap scene starts and the ground is visible.
- [ ] Player moves relative to camera orientation.
- [ ] Camera responds to mouse and gamepad right stick.
- [ ] Jump is limited to grounded state.
- [ ] Vehicle can be entered and exited with the interaction action.
- [ ] Vehicle accelerates, brakes, reverses and steers.
- [ ] Touch controls appear on a touchscreen device.
- [ ] Touch movement, camera-look, jump, run and vehicle controls work.
- [ ] No runtime errors during a 10-minute desktop smoke test.

Record Godot version, OS, commit SHA, test steps, expected/actual results and logs.
