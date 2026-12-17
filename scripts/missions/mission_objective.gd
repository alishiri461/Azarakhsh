class_name MissionObjective
extends Resource
## Data-only mission objective definition.

@export var objective_id: StringName
@export var title_key: StringName
@export_multiline var description: String
@export_range(1, 999, 1) var required_amount := 1
