# Architecture — Azarakhsh

## Style

Modular Monolith. Runtime services are ordinary Nodes composed by GameRoot; no global Autoloads are registered until their lifecycle and ownership are justified.

## Runtime composition

- GameRoot: composition root, service registration, save/restore and scene bootstrap.
- InputRouter: maps keyboard/gamepad and virtual touch controls to semantic actions.
- SaveService: bounded, versioned local persistence with temporary write and backup recovery.
- MissionManager: owns mission lifecycle and objective progress.
- MissionTrigger: reports world-triggered objective progress to MissionManager.
- HealthComponent: reusable health/damage/heal state with one-time death transition.
- WalletService: validates all local currency credits and debits.
- WantedManager: local wanted-level state and decay timer; it does not spawn police.
- LocalizationService: offline Persian/English seed dictionary.
- PlayerController: character movement, third-person camera, health and vehicle interaction.
- VehicleController: isolated arcade vehicle movement and driver lifecycle.
- TouchControls: mobile-only virtual joystick, camera drag and action buttons.
- GameHUD: presentation-only status display.

## Dependency rules

- UI does not own gameplay state.
- MissionManager owns mission progression.
- Player and Vehicle do not depend on UI scenes.
- Platform input is normalized at InputRouter.
- Data definitions use Resources; runtime progress remains outside shared Resource assets.
- Signals are preferred for service-to-presentation communication.
- GameRoot is the composition root; it is not a general-purpose gameplay manager.

## Persistence contract

The current save document stores a schema version, timestamp and plain data dictionaries for player position/health, wallet balance and wanted level. The service bounds file size, validates the schema, writes through a temporary file and keeps one previous backup. Mission progress and vehicle occupancy/transform are not persisted yet.

## Known prototype limitations

- World and character are primitive greybox geometry.
- Vehicle physics is arcade kinematic movement, not a production suspension/wheel simulation.
- Camera collision avoidance and production camera smoothing are not implemented.
- TV Remote focus navigation and final menus remain incomplete.
- Mission resources and authored mission content are not yet supplied.
- Wanted level is state only; police pursuit AI is not implemented.
- Save schema migration, vehicle persistence and device-level corruption/recovery tests remain.
- No Godot import, runtime execution or profiling has yet been performed.

## Performance direction

Profile real devices before locking quality settings. Use LOD, visibility strategy, baked lighting where appropriate, MultiMesh for repeated props, compressed textures and bounded active AI/physics workloads.
