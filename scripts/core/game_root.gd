extends Node3D
## Composition root. Creates runtime services and the initial playable greybox.
## Keep gameplay rules out of this script.

const INPUT_ROUTER := preload("res://scripts/input/input_router.gd")
const SAVE_SERVICE := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER := preload("res://scripts/missions/mission_manager.gd")
const WORLD_SCENE := preload("res://scenes/world/test_world.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const VEHICLE_SCENE := preload("res://scenes/vehicles/vehicle.tscn")
const HUD_SCENE := preload("res://scenes/ui/game_hud.tscn")

var input_router: Node
var save_service: Node
var mission_manager: Node
var game_mode: GameState.Mode = GameState.Mode.BOOT

func _ready() -> void:
	_register_services()
	_build_initial_world()
	_set_game_mode(GameState.Mode.PLAYING)
	print("Azarakhsh foundation loaded. Device/runtime qualification is pending.")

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

func _build_initial_world() -> void:
	var world := WORLD_SCENE.instantiate()
	world.name = "World"
	add_child(world)

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0.0, 1.0, 4.0)
	add_child(player)

	var vehicle := VEHICLE_SCENE.instantiate()
	vehicle.name = "TestVehicle"
	vehicle.position = Vector3(5.0, 0.5, 0.0)
	add_child(vehicle)

	var hud := HUD_SCENE.instantiate()
	hud.name = "HUD"
	add_child(hud)

func _set_game_mode(next_mode: GameState.Mode) -> void:
	game_mode = next_mode
	get_tree().paused = next_mode == GameState.Mode.PAUSED
