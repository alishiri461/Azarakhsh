extends Node3D
## Composition root. Creates runtime services and the initial playable greybox.

const INPUT_ROUTER := preload("res://scripts/input/input_router.gd")
const SAVE_SERVICE := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER := preload("res://scripts/missions/mission_manager.gd")
const LOCALIZATION_SERVICE := preload("res://scripts/localization/localization_service.gd")
const WALLET_SERVICE := preload("res://scripts/core/wallet_service.gd")
const WANTED_MANAGER := preload("res://scripts/core/wanted_manager.gd")
const WORLD_SCENE := preload("res://scenes/world/test_world.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const VEHICLE_SCENE := preload("res://scenes/vehicles/vehicle.tscn")
const HUD_SCENE := preload("res://scenes/ui/game_hud.tscn")
const TOUCH_CONTROLS_SCENE := preload("res://scenes/ui/touch_controls.tscn")

var input_router: Node
var save_service: Node
var mission_manager: Node
var localization_service: Node
var wallet_service: Node
var wanted_manager: Node
var game_mode: GameState.Mode = GameState.Mode.BOOT

func _ready() -> void:
	_register_services()
	_build_initial_world()
	_set_game_mode(GameState.Mode.PLAYING)
	print("Azarakhsh foundation loaded. Runtime qualification is pending.")

func _register_services() -> void:
	input_router = INPUT_ROUTER.new()
	input_router.name = "InputRouter"
	add_child(input_router)

	save_service = SAVE_SERVICE.new()
	save_service.name = "SaveService"
	add_child(save_service)

	mission_manager = MISSION_MANAGER.new()
	mission_manager.name = "MissionManager"
	add_child(mission_manager)
	mission_manager.connect("mission_completed", _on_mission_completed)

	localization_service = LOCALIZATION_SERVICE.new()
	localization_service.name = "LocalizationService"
	add_child(localization_service)

	wallet_service = WALLET_SERVICE.new()
	wallet_service.name = "WalletService"
	add_child(wallet_service)

	wanted_manager = WANTED_MANAGER.new()
	wanted_manager.name = "WantedManager"
	add_child(wanted_manager)

func _build_initial_world() -> void:
	var world := WORLD_SCENE.instantiate()
	world.name = "World"
	add_child(world)

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0.0, 1.0, 4.0)
	player.connect("died", _on_player_died)
	add_child(player)

	var vehicle := VEHICLE_SCENE.instantiate()
	vehicle.name = "TestVehicle"
	vehicle.position = Vector3(5.0, 0.5, 0.0)
	add_child(vehicle)

	var hud := HUD_SCENE.instantiate()
	hud.name = "HUD"
	add_child(hud)

	var touch_controls := TOUCH_CONTROLS_SCENE.instantiate()
	touch_controls.name = "TouchControls"
	add_child(touch_controls)

func _on_mission_completed(_mission_id: StringName, reward_money: int) -> void:
	if reward_money > 0:
		wallet_service.call("add_money", reward_money)

func _on_player_died(_source: Node) -> void:
	game_mode = GameState.Mode.GAME_OVER
	print("Player defeated. Game-over flow is not implemented yet.")

func _set_game_mode(next_mode: GameState.Mode) -> void:
	game_mode = next_mode
	get_tree().paused = next_mode == GameState.Mode.PAUSED
