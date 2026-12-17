class_name MissionTrigger
extends Area3D
## World trigger that reports objective progress without owning mission state.

@export var objective_id: StringName
@export_range(1, 999, 1) var progress_amount := 1
@export var one_shot := true

var _mission_manager: Node
var _activated := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_mission_manager = get_tree().root.find_child("MissionManager", true, false)

func _on_body_entered(body: Node3D) -> void:
	if _activated or not (body is PlayerController) or objective_id == &"":
		return
	if _mission_manager == null:
		push_warning("MissionTrigger could not find MissionManager.")
		return
	var accepted := bool(_mission_manager.call("add_objective_progress", objective_id, progress_amount))
	if accepted and one_shot:
		_activated = true
		monitoring = false
