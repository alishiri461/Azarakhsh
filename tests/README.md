# Test Strategy

This repository intentionally does not add a CI workflow or claim automated test execution.

## Current manual smoke-test checklist

- [ ] Project imports in the target Godot editor without parse errors.
- [ ] Bootstrap scene starts and the ground is visible.
- [ ] Player moves relative to camera orientation.
- [ ] Jump is limited to grounded state.
- [ ] Vehicle can be entered and exited with the interaction action.
- [ ] Vehicle accelerates, brakes, reverses and steers.
- [ ] SaveService round-trips a valid dictionary.
- [ ] Invalid or unsupported save files are rejected.
- [ ] MissionManager rejects invalid definitions and completes all objectives.
- [ ] No runtime errors during a 10-minute desktop smoke test.

Record Godot version, OS, commit SHA, test steps, expected/actual results and logs.
