# Input Design

## Semantic actions

Gameplay consumes semantic actions only: movement, look, jump, run, interact, vehicle acceleration/brake/steer and pause.

## Adapters

- Keyboard: development and desktop testing.
- Gamepad: primary Android TV gameplay input; left stick movement/steering, right stick camera, face buttons for actions and triggers for driving.
- Touch: virtual joystick, camera drag region and action buttons through TouchControls.
- TV Remote: D-Pad focus navigation and activation in MainMenu/PauseMenu; not a full gameplay controller.

## Rules

- Platform UI must not implement movement or vehicle physics.
- InputRouter is the single mapping boundary.
- Touch button actions must be released on button-up and app focus loss.
- Virtual axes are clamped to unit length.
- PauseController is the single owner of pause transitions.
- Device-specific deadzones, trigger polarity, reconnect and focus-loss behavior require real-device qualification.
