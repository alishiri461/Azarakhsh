extends Node
## Owns mission lifecycle and objective progress. UI observes signals only.

signal mission_started(mission_id: StringName)
signal objective_progress_changed(objective_id: StringName, current: int, required: int)
signal mission_completed(mission_id: StringName, reward_money: int)
signal mission_failed(mission_id: StringName, reason: String)

enum Status { IDLE, ACTIVE, COMPLETED, FAILED }

var status: Status = Status.IDLE
var active_mission: MissionDefinition
var _progress: Dictionary = {}

func start_mission(definition: MissionDefinition) -> bool:
	if definition == null or not definition.is_valid_definition():
		push_warning("Mission definition is invalid.")
		return false
	if status == Status.ACTIVE:
		push_warning("Cannot start a mission while another mission is active.")
		return false

	active_mission = definition
	status = Status.ACTIVE
	_progress.clear()
	for objective: MissionObjective in definition.objectives:
		_progress[objective.objective_id] = 0
	mission_started.emit(definition.mission_id)
	return true

func add_objective_progress(objective_id: StringName, amount: int = 1) -> bool:
	if status != Status.ACTIVE or amount <= 0 or not _progress.has(objective_id):
		return false

	var objective := _find_objective(objective_id)
	if objective == null:
		return false

	var current := int(_progress[objective_id])
	var remaining := objective.required_amount - current
	var updated := objective.required_amount if amount >= remaining else current + amount
	_progress[objective_id] = updated
	objective_progress_changed.emit(objective_id, updated, objective.required_amount)

	if _all_objectives_complete():
		_complete_active_mission()
	return true

func fail_active_mission(reason: String) -> void:
	if status != Status.ACTIVE or active_mission == null:
		return
	status = Status.FAILED
	mission_failed.emit(active_mission.mission_id, reason)

func get_progress_snapshot() -> Dictionary:
	return _progress.duplicate(true)

func _find_objective(objective_id: StringName) -> MissionObjective:
	for objective: MissionObjective in active_mission.objectives:
		if objective.objective_id == objective_id:
			return objective
	return null

func _all_objectives_complete() -> bool:
	for objective: MissionObjective in active_mission.objectives:
		if int(_progress.get(objective.objective_id, 0)) < objective.required_amount:
			return false
	return true

func _complete_active_mission() -> void:
	status = Status.COMPLETED
	mission_completed.emit(active_mission.mission_id, active_mission.reward_money)
