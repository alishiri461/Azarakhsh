extends Node
## Minimal third-person hitscan weapon. No ammo, animation or projectile effects in this greybox.

signal shot_fired
signal hit_confirmed(target: Node, damage: float)

@export_range(1.0, 100.0, 1.0) var damage := 25.0
@export_range(5.0, 200.0, 1.0) var range_meters := 45.0
@export_range(0.05, 2.0, 0.05) var fire_interval := 0.25
@export_flags_3d_physics var collision_mask := 1

@onready var owner_node: Node3D = get_parent() as Node3D
@onready var camera: Camera3D = $"../CameraPivot/Camera3D"

var _input_router: Node
var _cooldown_remaining := 0.0

func _ready() -> void:
	_input_router = get_tree().root.find_child("InputRouter", true, false)

func _physics_process(delta: float) -> void:
	_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
	if _input_router == null or _cooldown_remaining > 0.0:
		return
	if not bool(_input_router.call("is_action_just_pressed", "attack")):
		return
	if owner_node.has_method("is_in_vehicle") and bool(owner_node.call("is_in_vehicle")):
		return
	var health_node := owner_node.get_node_or_null("HealthComponent")
	if health_node != null and bool(health_node.call("is_dead")):
		return
	fire()

func fire() -> bool:
	if _cooldown_remaining > 0.0 or camera == null:
		return false

	_cooldown_remaining = fire_interval
	shot_fired.emit()

	var origin := camera.global_position
	var target_position := origin - camera.global_basis.z * range_meters
	var query := PhysicsRayQueryParameters3D.create(origin, target_position, collision_mask)
	var owner_body := owner_node as CollisionObject3D
	if owner_body != null:
		query.exclude = [owner_body.get_rid()]
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var space_state := owner_node.get_world_3d().direct_space_state
	var hit := space_state.intersect_ray(query)
	if hit.is_empty():
		return true

	var collider: Object = hit.get("collider")
	if not (collider is Node):
		return true

	var target := collider as Node
	var health_component: Node = target.find_child("HealthComponent", true, false)
	if health_component != null and health_component.has_method("apply_damage"):
		health_component.call("apply_damage", damage, owner_node)
		hit_confirmed.emit(target, damage)
	elif target.has_method("apply_damage"):
		target.call("apply_damage", damage, owner_node)
		hit_confirmed.emit(target, damage)

	return true
