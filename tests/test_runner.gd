extends SceneTree
## Lightweight headless test runner. Run with:
## godot --headless --path . --script res://tests/test_runner.gd

const SAVE_SERVICE_SCRIPT := preload("res://scripts/save/save_service.gd")
const MISSION_MANAGER_SCRIPT := preload("res://scripts/missions/mission_manager.gd")
const MISSION_DEFINITION_SCRIPT := preload("res://scripts/missions/mission_definition.gd")
const MISSION_OBJECTIVE_SCRIPT := preload("res://scripts/missions/mission_objective.gd")

var _failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test_mission_lifecycle()
	_test_save_round_trip()
	_report_and_exit()

func _test_mission_lifecycle() -> void:
	var manager: Node = MISSION_MANAGER_SCRIPT.new()
	root.add_child(manager)

	var invalid_mission: Resource = MISSION_DEFINITION_SCRIPT.new()
	_expect(not manager.start_mission(invalid_mission), "MissionManager rejects an empty mission definition.")

	var objective: Resource = MISSION_OBJECTIVE_SCRIPT.new()
	objective.set("objective_id", &"reach_destination")
	objective.set("required_amount", 2)

	var mission: Resource = MISSION_DEFINITION_SCRIPT.new()
	mission.set("mission_id", &"test_mission")
	mission.set("objectives", [objective])

	_expect(manager.start_mission(mission), "MissionManager starts a valid mission.")
	_expect(manager.add_objective_progress(&"reach_destination"), "Mission objective accepts progress.")
	_expect(manager.status == manager.Status.ACTIVE, "Mission remains active before objective completion.")
	_expect(manager.add_objective_progress(&"reach_destination"), "Mission objective accepts final progress.")
	_expect(manager.status == manager.Status.COMPLETED, "Mission completes after all objectives are satisfied.")
	_expect(not manager.add_objective_progress(&"reach_destination"), "Completed mission rejects additional progress.")

	manager.queue_free()

func _test_save_round_trip() -> void:
	var service: Node = SAVE_SERVICE_SCRIPT.new()
	root.add_child(service)
	var payload := {
		"player": {"health": 87, "position": [1.0, 2.0, 3.0]},
		"wallet": {"balance": 1250},
	}
	_expect(service.save_game(payload), "SaveService writes a valid save.")
	var loaded: Dictionary = service.load_game()
	_expect(loaded == payload, "SaveService round-trips the payload without data loss.")

	var save_path := ProjectSettings.globalize_path("user://savegame.json")
	var file := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	if file != null:
		file.store_string("{invalid-json")
		file.close()
	_expect(service.load_game().is_empty(), "SaveService rejects malformed JSON.")
	_expect(not FileAccess.file_exists("user://savegame.json") or FileAccess.get_file_as_string("user://savegame.json") == "{invalid-json", "Malformed save remains untouched for diagnosis.")

	if FileAccess.file_exists("user://savegame.json"):
		DirAccess.remove_absolute(save_path)
	if FileAccess.file_exists("user://savegame.tmp"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.tmp"))
	if FileAccess.file_exists("user://savegame.bak"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.bak"))
	service.queue_free()

func _expect(condition: bool, message: String) -> void:
	if condition:
		print("[PASS] ", message)
	else:
		_failures.append(message)
		push_error("[FAIL] " + message)

func _report_and_exit() -> void:
	print("Test summary: %d passed, %d failed." % [10 - _failures.size(), _failures.size()])
	quit(1 if not _failures.is_empty() else 0)
