class_name MissionDefinition
extends Resource
## Authorable mission data. Runtime progress is owned by MissionManager.

@export var mission_id: StringName
@export var title_key: StringName
@export_multiline var description: String
@export var objectives: Array[MissionObjective] = []
@export_range(0, 10000000, 1) var reward_money := 0

func is_valid_definition() -> bool:
	if mission_id == &"" or objectives.is_empty() or reward_money < 0:
		return false
	var seen_ids: Dictionary = {}
	for objective: MissionObjective in objectives:
		if objective == null or objective.objective_id == &"" or objective.required_amount < 1:
			return false
		if seen_ids.has(objective.objective_id):
			return false
		seen_ids[objective.objective_id] = true
	return true
