# Architecture — Azarakhsh

## Style

Modular Monolith. Runtime services are ordinary Nodes composed by GameRoot; no global Autoloads are registered until their lifecycle and ownership are justified.

## Runtime composition

- GameRoot: composition root and scene bootstrap only.
- InputRouter: maps keyboard/gamepad and virtual touch controls to semantic actions.
- SaveService: versioned local persistence; serializes data, never live Nodes.
- MissionManager: owns mission lifecycle and objective progress.
- LocalizationService: offline Persian/English seed dictionary.
- PlayerController: character movement, third-person camera and vehicle interaction.
- VehicleController: isolated arcade vehicle movement and driver lifecycle.
- TouchControls: mobile-only virtual joystick, camera drag and action buttons.
- GameHUD: presentation-only debug HUD.

## Dependency rules

- UI does not own gameplay state.
- MissionManager owns mission progression.
- Player and Vehicle do not depend on UI scenes.
- Platform input is normalized at InputRouter.
- Data definitions use Resources; runtime progress remains outside shared Resource assets.
- Signals are preferred for service-to-presentation communication.

## Known prototype limitations

- World and character are primitive greybox geometry.
- Vehicle physics is arcade kinematic movement, not a production suspension/wheel simulation.
- Camera collision avoidance and production camera smoothing are not implemented.
- TV Remote focus navigation and final menus remain incomplete.
- Save schema is versioned but requires corruption/recovery and migration tests.
- No Godot import, runtime execution or profiling has yet been performed.

## Performance direction

Profile real devices before locking quality settings. Use LOD, visibility strategy, baked lighting where appropriate, MultiMesh for repeated props, compressed textures and bounded active AI/physics workloads.
