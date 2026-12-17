# Test Strategy

A small headless GDScript test runner is included; it does not require CI.

## Run automated foundation tests

From the repository root:

```powershell
godot --headless --path . --script res://tests/test_runner.gd
```

The runner covers:
- Mission definition validation and mission lifecycle.
- Save write/read round-trip and backup recovery after primary corruption.
- Health damage, healing and death-state behavior.
- Wallet credits, debits and insufficient-funds rejection.
- Wanted-level bounds, restoration and clearing.
- InputRouter virtual action edges and movement-axis clamping.
- Vehicle transform persistence validation.

## Manual runtime smoke test

- [ ] Project imports in the target Godot editor without parse errors.
- [ ] Bootstrap scene starts and the ground is visible.
- [ ] Player moves relative to camera orientation.
- [ ] Camera responds to mouse and gamepad right stick.
- [ ] Jump is limited to grounded state.
- [ ] Vehicle can be entered and exited with the interaction action.
- [ ] Vehicle accelerates, brakes, reverses and steers.
- [ ] Hitscan fire damages the training target and respects cooldown.
- [ ] Touch controls appear on a touchscreen device.
- [ ] Touch movement, camera-look, jump, run and vehicle controls work.
- [ ] HUD reflects health, wallet and wanted-level changes.
- [ ] No runtime errors during a 10-minute desktop smoke test.

Record Godot version, OS, commit SHA, test steps, expected/actual results and logs.
