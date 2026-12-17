extends SceneTree
## Lightweight headless test runner. Run with:
## godot --headless --path . --script res://tests/test_runner.gd

const SAVE_SERVICE_SCRIPT := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER_SCRIPT := preload("res://scripts/missions/mission_manager.gd")
const MISSION_DEFINITION_SCRIPT := preload("res://scripts/missions/mission_definition.gd")
const MISSION_OBJECTIVE_SCRIPT := preload("res://scripts/missions/mission_objective.gd")
const HEALTH_COMPONENT_SCRIPT := preload("res://scripts/core/health_component.gd")
const WALLET_SERVICE_SCRIPT := preload("res://scripts/core/wallet_service.gd")
const WANTED_MANAGER_SCRIPT := preload("res://scripts/core/wanted_manager.gd")
const INPUT_ROUTER_SCRIPT := preload("res://scripts/input/input_router.gd")
const VEHICLE_SCENE := preload("res://scenes/vehicles/vehicle.tscn")

var _failures: Array[String] = []
var _passed_count := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test_mission_lifecycle()
	_test_save_round_trip_and_recovery()
	_test_health_component()
	_test_wallet_service()
	_test_wanted_manager()
	_test_input_router()
	_test_vehicle_save_state()
	_report_and_exit()

func _test_mission_lifecycle() -> void:
	var manager: Node = MISSION_MANAGER_SCRIPT.new()
	root.add_child(manager)

	var invalid_mission: Resource = MISSION_DEFINITION_SCRIPT.new()
	_expect(not bool(manager.call("start_mission", invalid_mission)), "MissionManager rejects an empty mission definition.")

	var objective: MissionObjective = MISSION_OBJECTIVE_SCRIPT.new()
	objective.objective_id = &"reach_destination"
	objective.required_amount = 2

	var mission: MissionDefinition = MISSION_DEFINITION_SCRIPT.new()
	mission.mission_id = &"test_mission"
	mission.objectives.append(objective)

	_expect(bool(manager.call("start_mission", mission)), "MissionManager starts a valid mission.")
	_expect(bool(manager.call("add_objective_progress", &"reach_destination")), "Mission objective accepts progress.")
	_expect(int(manager.get("status")) == 1, "Mission remains active before objective completion.")
	_expect(bool(manager.call("add_objective_progress", &"reach_destination")), "Mission objective accepts final progress.")
	_expect(int(manager.get("status")) == 2, "Mission completes after all objectives are satisfied.")
	_expect(not bool(manager.call("add_objective_progress", &"reach_destination")), "Completed mission rejects additional progress.")

	manager.queue_free()

func _test_save_round_trip_and_recovery() -> void:
	var service: Node = SAVE_SERVICE_SCRIPT.new()
	root.add_child(service)
	var payload := {
		"player": {"health": 87, "position": [1.0, 2.0, 3.0]},
		"wallet": {"balance": 1250},
	}
	_expect(bool(service.call("save_game", payload)), "SaveService writes a valid save.")
	var loaded: Dictionary = service.call("load_game")
	_expect(loaded == payload, "SaveService round-trips the payload without data loss.")

	var newer_payload := {"player": {"health": 55}, "wallet": {"balance": 1500}}
	_expect(bool(service.call("save_game", newer_payload)), "SaveService rotates the previous save to backup.")
	var file := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	if file != null:
		file.store_string("{invalid-json")
		file.close()

	var recovered: Dictionary = service.call("load_game")
	_expect(recovered == payload, "SaveService recovers the previous valid backup after primary corruption.")

	for save_path: String in ["user://savegame.json", "user://savegame.tmp", "user://savegame.bak", "user://savegame.corrupt"]:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	service.queue_free()

func _test_health_component() -> void:
	var health: Node = HEALTH_COMPONENT_SCRIPT.new()
	root.add_child(health)
	_expect(is_equal_approx(float(health.get("current_health")), 100.0), "HealthComponent initializes to maximum health.")
	_expect(bool(health.call("apply_damage", 25.0)), "HealthComponent accepts positive damage.")
	_expect(is_equal_approx(float(health.get("current_health")), 75.0), "HealthComponent applies damage accurately.")
	_expect(bool(health.call("heal", 10.0)), "HealthComponent accepts healing.")
	_expect(is_equal_approx(float(health.get("current_health")), 85.0), "HealthComponent applies healing accurately.")
	_expect(bool(health.call("apply_damage", 100.0)), "HealthComponent accepts lethal damage.")
	_expect(bool(health.call("is_dead")), "HealthComponent enters the dead state.")
	_expect(not bool(health.call("heal", 10.0)), "Dead entities cannot be healed by the base component.")
	health.queue_free()

func _test_wallet_service() -> void:
	var wallet: Node = WALLET_SERVICE_SCRIPT.new()
	root.add_child(wallet)
	_expect(bool(wallet.call("add_money", 100)), "WalletService accepts a positive credit.")
	_expect(bool(wallet.call("spend_money", 40)), "WalletService accepts an affordable debit.")
	_expect(int(wallet.get("balance")) == 60, "WalletService maintains the correct balance.")
	_expect(not bool(wallet.call("spend_money", 100)), "WalletService rejects spending beyond the balance.")
	_expect(not bool(wallet.call("add_money", -5)), "WalletService rejects negative credits.")
	wallet.queue_free()

func _test_wanted_manager() -> void:
	var wanted: Node = WANTED_MANAGER_SCRIPT.new()
	root.add_child(wanted)
	_expect(int(wanted.call("raise_wanted", 2)) == 2, "WantedManager raises the wanted level.")
	_expect(not bool(wanted.call("restore_level", 4)), "WantedManager rejects levels outside its configured range.")
	_expect(bool(wanted.call("restore_level", 1)), "WantedManager restores a valid saved level.")
	wanted.call("clear_wanted")
	_expect(int(wanted.get("level")) == 0, "WantedManager clears the wanted level.")
	wanted.queue_free()

func _test_input_router() -> void:
	var router: Node = INPUT_ROUTER_SCRIPT.new()
	root.add_child(router)
	router.call("set_virtual_action", "jump", true)
	_expect(bool(router.call("is_action_just_pressed", "jump")), "InputRouter reports a virtual action edge once.")
	_expect(not bool(router.call("is_action_just_pressed", "jump")), "InputRouter consumes a virtual action edge.")
	router.call("set_virtual_axis", "move", Vector2(1.0, -1.0))
	var move_vector: Vector2 = router.call("get_move_vector")
	_expect(move_vector.length() <= 1.001, "InputRouter clamps combined virtual movement axes.")
	router.call("clear_virtual_input")
	router.queue_free()

func _test_vehicle_save_state() -> void:
	var vehicle := VEHICLE_SCENE.instantiate() as Node3D
	root.add_child(vehicle)
	vehicle.global_position = Vector3(12.0, 0.5, -8.0)
	vehicle.rotation.y = 0.75
	var state: Dictionary = vehicle.call("get_save_state")
	vehicle.global_position = Vector3.ZERO
	vehicle.rotation.y = 0.0
	_expect(bool(vehicle.call("restore_save_state", state)), "VehicleController accepts a valid saved transform.")
	_expect(vehicle.global_position.is_equal_approx(Vector3(12.0, 0.5, -8.0)), "VehicleController restores its world position.")
	_expect(is_equal_approx(vehicle.rotation.y, 0.75), "VehicleController restores its yaw.")
	_expect(not bool(vehicle.call("restore_save_state", {"position": [1.0, 2.0]})), "VehicleController rejects malformed saved transforms.")
	vehicle.queue_free()

func _expect(condition: bool, message: String) -> void:
	if condition:
		_passed_count += 1
		print("[PASS] ", message)
	else:
		_failures.append(message)
		push_error("[FAIL] " + message)

func _report_and_exit() -> void:
	print("Test summary: %d passed, %d failed." % [_passed_count, _failures.size()])
	quit(1 if not _failures.is_empty() else 0)
