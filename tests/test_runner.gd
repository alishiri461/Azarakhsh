extends SceneTree
## Lightweight headless test runner. Run with:
## godot --headless --path . --script res://tests/test_runner.gd

const SAVE_SERVICE_SCRIPT := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER_SCRIPT := preload("res://scripts/missions/mission_manager.gd")
const MISSION_DEFINITION_SCRIPT := preload("res://scripts/missions/mission_definition.gd")
const MISSION_OBJECTIVE_SCRIPT := preload("res://scripts/missions/mission_objective.gd")

var _failures: Array[String] = []
var _passed_count := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test_mission_lifecycle()
	_test_save_round_trip_and_recovery()
	_report_and_exit()

func _test_mission_lifecycle() -> void:
	var manager: Node = MISSION_MANAGER_SCRIPT.new()
	root.add_child(manager)

	var invalid_mission: Resource = MISSION_DEFINITION_SCRIPT.new()
	_expect(not bool(manager.call("start_mission", invalid_mission)), "MissionManager rejects an empty mission definition.")

	var objective: Resource = MISSION_OBJECTIVE_SCRIPT.new()
	objective.set("objective_id", &"reach_destination")
	objective.set("required_amount", 2)

	var mission: Resource = MISSION_DEFINITION_SCRIPT.new()
	mission.set("mission_id", &"test_mission")
	mission.set("objectives", [objective])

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

	if FileAccess.file_exists("user://savegame.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.json"))
	if FileAccess.file_exists("user://savegame.tmp"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.tmp"))
	if FileAccess.file_exists("user://savegame.bak"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.bak"))
	service.queue_free()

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
