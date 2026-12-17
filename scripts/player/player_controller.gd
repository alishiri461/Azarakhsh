class_name PlayerController
extends CharacterBody3D
## Third-person movement controller. Animation and production character assets are separate.

@export_range(1.0, 12.0, 0.1) var walk_speed := 4.5
@export_range(1.0, 18.0, 0.1) var run_speed := 7.0
@export_range(1.0, 30.0, 0.1) var acceleration := 18.0
@export_range(0.1, 5.0, 0.1) var jump_velocity := 4.5
@export_range(0.1, 1.0, 0.05) var mouse_sensitivity := 0.003

@onready var camera_pivot: Node3D = $CameraPivot

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var _active_vehicle: VehicleController
var _input_router: Node

func _ready() -> void:
	_input_router = get_tree().root.find_child("InputRouter", true, false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotation.x = clampf(
			camera_pivot.rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(-55.0),
			deg_to_rad(35.0)
		)
	if event.is_action_pressed("pause"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

func _physics_process(delta: float) -> void:
	if _active_vehicle != null:
		return

	var move_input := _get_move_input()
	var camera_basis := camera_pivot.global_basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction := (right * move_input.x + forward * -move_input.y).normalized()
	var target_speed := run_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	var target_velocity := direction * target_speed

	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif _is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	if direction.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)

	move_and_slide()

	if _is_action_just_pressed("interact"):
		_try_enter_nearest_vehicle()

func _get_move_input() -> Vector2:
	if _input_router != null and _input_router.has_method("get_move_vector"):
		return _input_router.get_move_vector()
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")

func _is_action_just_pressed(action_name: String) -> bool:
	if _input_router != null and _input_router.has_method("is_action_just_pressed"):
		return _input_router.is_action_just_pressed(action_name)
	return Input.is_action_just_pressed(action_name)

func _try_enter_nearest_vehicle() -> void:
	var nearest: VehicleController
	var nearest_distance := 3.0
	for candidate: Node in get_tree().get_nodes_in_group("vehicles"):
		if not candidate is VehicleController:
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	if nearest != null:
		nearest.enter_vehicle(self)

func _set_vehicle(vehicle: VehicleController) -> void:
	_active_vehicle = vehicle
	visible = vehicle == null
	set_physics_process(vehicle == null)
	if vehicle == null:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
