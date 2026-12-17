extends Node3D
## Composition root. Creates runtime services, restores session state and builds greybox gameplay.

const INPUT_ROUTER := preload("res://scripts/input/input_router.gd")
const PAUSE_CONTROLLER := preload("res://scripts/ui/pause_controller.gd")
const SAVE_SERVICE := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER := preload("res://scripts/missions/mission_manager.gd")
const LOCALIZATION_SERVICE := preload("res://scripts/localization/localization_service.gd")
const WALLET_SERVICE := preload("res://scripts/core/wallet_service.gd")
const WANTED_MANAGER := preload("res://scripts/core/wanted_manager.gd")
const WORLD_SCENE := preload("res://scenes/world/test_world.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const VEHICLE_SCENE := preload("res://scenes/vehicles/vehicle.tscn")
const TRAINING_DUMMY_SCENE := preload("res://scenes/ai/training_dummy.tscn")
const HUD_SCENE := preload("res://scenes/ui/game_hud.tscn")
const TOUCH_CONTROLS_SCENE := preload("res://scenes/ui/touch_controls.tscn")

var input_router: Node
var pause_controller: Node
var save_service: Node
var mission_manager: Node
var localization_service: Node
var wallet_service: Node
var wanted_manager: Node
var player_instance: Node3D
var vehicle_instance: Node3D
var game_mode: int = GameState.Mode.BOOT
var _mode_before_pause: int = GameState.Mode.PLAYING

func _ready() -> void:
	_register_services()
	_build_initial_world()
	_set_game_mode(GameState.Mode.PLAYING)
	_restore_game_state()
	print("Azarakhsh foundation loaded. Runtime qualification is pending.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game_state()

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

	pause_controller = PAUSE_CONTROLLER.new()
	pause_controller.name = "PauseController"
	add_child(pause_controller)
	pause_controller.connect("pause_state_changed", _on_pause_state_changed)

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

	player_instance = PLAYER_SCENE.instantiate() as Node3D
	player_instance.name = "Player"
	player_instance.position = Vector3(0.0, 1.0, 4.0)
	player_instance.connect("died", _on_player_died)
	add_child(player_instance)

	vehicle_instance = VEHICLE_SCENE.instantiate() as Node3D
	vehicle_instance.name = "TestVehicle"
	vehicle_instance.position = Vector3(5.0, 0.5, 0.0)
	add_child(vehicle_instance)

	var hud := HUD_SCENE.instantiate()
	hud.name = "HUD"
	add_child(hud)

	var touch_controls := TOUCH_CONTROLS_SCENE.instantiate()
	touch_controls.name = "TouchControls"
	add_child(touch_controls)

func _restore_game_state() -> void:
	var data: Dictionary = save_service.call("load_game")
	if data.is_empty():
		return

	var wallet_data: Variant = data.get("wallet", {})
	if wallet_data is Dictionary and wallet_data.has("balance"):
		wallet_service.call("set_balance", int(wallet_data["balance"]))

	var wanted_data: Variant = data.get("wanted", {})
	if wanted_data is Dictionary and wanted_data.has("level"):
		wanted_manager.call("restore_level", int(wanted_data["level"]))

	var vehicle_data: Variant = data.get("vehicle", {})
	if vehicle_data is Dictionary:
		vehicle_instance.call("restore_save_state", vehicle_data)

	var player_data: Variant = data.get("player", {})
	if player_data is Dictionary:
		var position_data: Variant = player_data.get("position", [])
		if position_data is Array and position_data.size() == 3:
			var x := float(position_data[0])
			var y := float(position_data[1])
			var z := float(position_data[2])
			if is_finite(x) and is_finite(y) and is_finite(z) and absf(x) <= 100000.0 and absf(y) <= 100000.0 and absf(z) <= 100000.0:
				player_instance.global_position = Vector3(x, y, z)

		var health_node := player_instance.get_node_or_null("HealthComponent")
		if health_node != null and player_data.has("health"):
			health_node.call("set_health", float(player_data["health"]))
			if bool(player_data.get("in_vehicle", false)) and not bool(health_node.call("is_dead")):
				vehicle_instance.call("enter_vehicle", player_instance)

func _save_game_state() -> void:
	if save_service == null or player_instance == null or vehicle_instance == null:
		return
	if wallet_service == null or wanted_manager == null:
		return

	var health_node := player_instance.get_node_or_null("HealthComponent")
	var health_value := float(health_node.get("current_health")) if health_node != null else 100.0
	var position := player_instance.global_position
	var vehicle_state: Dictionary = vehicle_instance.call("get_save_state")
	var in_vehicle := bool(player_instance.call("is_in_vehicle"))
	var payload := {
		"player": {
			"position": [position.x, position.y, position.z],
			"health": health_value,
			"in_vehicle": in_vehicle,
		},
		"vehicle": vehicle_state,
		"wallet": {"balance": int(wallet_service.get("balance"))},
		"wanted": {"level": int(wanted_manager.get("level"))},
	}
	save_service.call("save_game", payload)

func _on_pause_state_changed(is_paused: bool) -> void:
	if is_paused:
		if game_mode != GameState.Mode.PAUSED:
			_mode_before_pause = game_mode
		game_mode = GameState.Mode.PAUSED
		_save_game_state()
	elif game_mode == GameState.Mode.PAUSED:
		game_mode = _mode_before_pause

func _on_mission_completed(_mission_id: StringName, reward_money: int) -> void:
	if reward_money > 0:
		wallet_service.call("add_money", reward_money)

func _on_player_died(_source: Node) -> void:
	game_mode = GameState.Mode.GAME_OVER
	_save_game_state()
	print("Player defeated. Game-over flow is not implemented yet.")

func _set_game_mode(next_mode: int) -> void:
	game_mode = next_mode
	get_tree().paused = next_mode == GameState.Mode.PAUSED
