# Input Design

## Semantic actions

Gameplay consumes semantic actions only: movement, jump, interact, vehicle acceleration/brake/steer and pause.

## Adapters

- Keyboard: development and desktop testing.
- Gamepad: primary Android TV gameplay input.
- Touch: virtual action/axis injection through InputRouter.
- TV Remote: menu focus and simple UI activation; not a full gameplay controller.

## Rules

- Platform UI must not implement movement or vehicle physics.
- InputRouter is the single mapping boundary.
- UI virtual controls call set_virtual_action / set_virtual_axis and release them on touch-up/cancel.
- Test axis inversion, deadzones, reconnect and focus-loss behavior on actual devices before release.
