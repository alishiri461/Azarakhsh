# Architecture — Azarakhsh

## Style

Modular Monolith. Runtime services are ordinary Nodes composed by GameRoot; no global Autoloads are registered until their lifecycle and ownership are justified.

## Runtime composition

- MainMenu: entry scene, locale preference and focus-driven navigation.
- GameRoot: gameplay composition root, service registration, save/restore and greybox scene bootstrap.
- PauseController / PauseMenu: pause state transitions and focus-driven resume/restart/main-menu actions.
- InputRouter: maps keyboard/gamepad and virtual touch controls to semantic actions.
- SaveService: bounded, versioned local persistence with temporary write and backup recovery.
- MissionManager: owns mission lifecycle and objective progress.
- MissionTrigger: reports world-triggered objective progress to MissionManager.
- HealthComponent: reusable health/damage/heal state with one-time death transition.
- WalletService: validates local currency credits and debits.
- WantedManager: local wanted-level state and decay timer; it does not spawn police.
- LocalizationService: offline Persian/English dictionary and persisted locale preference.
- PlayerController: character movement, third-person camera, health and vehicle interaction.
- WeaponController: physics-frame hitscan with cooldown and HealthComponent damage routing.
- VehicleController: arcade vehicle movement, driver lifecycle and vehicle camera.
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

The current save document stores a schema version, timestamp and plain data dictionaries for player position/health, wallet balance and wanted level. The service bounds file size, validates the schema, writes through a temporary file and keeps one previous backup. Mission progress is not persisted yet. Player occupancy, vehicle transform/speed, wallet and wanted level are included in the current snapshot. Locale preference is stored separately in user settings.

## Known prototype limitations

- World, character and training target are primitive greybox geometry.
- Vehicle physics is arcade kinematic movement, not a production suspension/wheel simulation.
- Camera collision avoidance and production camera smoothing are not implemented.
- Combat is a single hitscan prototype without ammo, weapon switching, animation, audio or enemy AI.
- TV Remote focus flow is implemented for menus but must be verified on actual TV hardware.
- Mission resources and authored mission content are not yet supplied.
- Wanted level is state only; police pursuit AI is not implemented.
- Save schema migration, vehicle persistence and device-level corruption/recovery tests remain.
- No Godot import, runtime execution or profiling has yet been performed.

## Performance direction

Profile real devices before locking quality settings. Use LOD, visibility strategy, baked lighting where appropriate, MultiMesh for repeated props, compressed textures and bounded active AI/physics workloads.
