# Architecture — Azarakhsh

## Architectural Style

Modular Monolith. ماژول‌ها در یک Godot application اجرا می‌شوند، اما مالکیت State و مرز مسئولیت‌ها مستقل نگه داشته می‌شود.

## Proposed Modules

- Core: bootstrap, game state, logging and lifecycle.
- Input: platform adapters and normalized gameplay actions.
- Player: movement, camera, interaction and animation.
- Vehicles: vehicle controller, entry/exit and vehicle state.
- World: districts, streaming boundaries and interactables.
- AI: pedestrians, enemies and police.
- Missions: data-driven mission definitions and state machine.
- Save: versioned local save schema and validation.
- UI: menus, HUD, pause and platform-specific layouts.
- Localization: Persian and English resources.

## Autoload Policy

Autoloads must remain limited to truly application-wide services. Candidate services:
- GameManager
- InputManager
- MissionManager
- SaveManager
- LocalizationManager
- AudioManager

Do not register these until their lifecycle and ownership are implemented. UI should remain scene-based unless a demonstrated global lifecycle requirement exists.

## Dependency Rules

- UI sends commands and renders state; it does not own gameplay state.
- MissionManager owns mission progression.
- Player and Vehicle do not depend on UI scenes.
- Input adapters map Touch/Gamepad/Remote to shared semantic actions.
- Cross-module communication should prefer typed interfaces and signals over direct scene-tree searches.
- Data definitions should use Resources where this improves validation and authoring.

## Performance Strategy

- Profile on real Android reference devices before locking renderer settings.
- Use LOD, visibility/occlusion strategy, baked lighting where appropriate, MultiMesh for repeated props, compressed textures and simplified collision.
- Bound active NPC and physics workloads.
- Avoid expensive real-time shadows, post-processing and particles until measured.
- TV and mobile may require different quality presets.

## Reliability

- Save data must be versioned and validated.
- Runtime errors should be observable and actionable.
- Feature status distinguishes IMPLEMENTED, RUNTIME_VERIFIED and ACCEPTED.
- No feature is accepted without reproducible evidence.

## Current State

This document defines intended boundaries. The codebase is only a bootstrap scaffold; no gameplay module or runtime behavior has been qualified.
