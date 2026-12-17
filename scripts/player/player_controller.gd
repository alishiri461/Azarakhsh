class_name PlayerController
extends CharacterBody3D
## Third-person movement controller. Animation and production character assets are separate.

signal died(source: Node)

@export_range(1.0, 12.0, 0.1) var walk_speed := 4.5
@export_range(1.0, 18.0, 0.1) var run_speed := 7.0
@export_range(1.0, 30.0, 0.1) var acceleration := 18.0
@export_range(0.1, 5.0, 0.1) var jump_velocity := 4.5
@export_range(0.1, 1.0, 0.05) var mouse_sensitivity := 0.003
@export_range(0.5, 5.0, 0.1) var stick_look_speed := 2.2

@onready var camera_pivot: Node3D = $CameraPivot
@onready var health_component: HealthComponent = $HealthComponent

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var _is_in_vehicle := false
var _input_router: Node

func _ready() -> void:
	_input_router = get_tree().root.find_child("InputRouter", true, false)
	health_component.died.connect(_on_health_depleted)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func apply_damage(amount: float, source: Node = null) -> bool:
	return health_component.apply_damage(amount, source)

func heal(amount: float) -> bool:
	return health_component.heal(amount)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_camera_delta(event.relative)
	if event is InputEventKey and event.is_action_pressed("pause"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

func _physics_process(delta: float) -> void:
	if _is_in_vehicle or health_component.is_dead():
		return

	_update_camera_from_controller(delta)
	var move_input := _get_move_input()
	var camera_basis := camera_pivot.global_basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction := (right * move_input.x + forward * -move_input.y).normalized()
	var target_speed := run_speed if _is_action_pressed("run") else walk_speed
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

func _update_camera_from_controller(delta: float) -> void:
	if _input_router == null:
		return
	var look_vector: Vector2 = _input_router.call("get_look_vector")
	camera_pivot.rotate_y(-look_vector.x * stick_look_speed * delta)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - look_vector.y * stick_look_speed * delta,
		deg_to_rad(-55.0),
		deg_to_rad(35.0)
	)
	var touch_delta: Vector2 = _input_router.call("consume_look_delta")
	_apply_camera_delta(touch_delta)

func _apply_camera_delta(delta: Vector2) -> void:
	camera_pivot.rotate_y(-delta.x * mouse_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - delta.y * mouse_sensitivity,
		deg_to_rad(-55.0),
		deg_to_rad(35.0)
	)

func _get_move_input() -> Vector2:
	if _input_router != null:
		var movement: Vector2 = _input_router.call("get_move_vector")
		return movement
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")

func _is_action_pressed(action_name: String) -> bool:
	if _input_router != null:
		return bool(_input_router.call("is_action_pressed", action_name))
	return Input.is_action_pressed(action_name)

func _is_action_just_pressed(action_name: String) -> bool:
	if _input_router != null:
		return bool(_input_router.call("is_action_just_pressed", action_name))
	return Input.is_action_just_pressed(action_name)

func _try_enter_nearest_vehicle() -> void:
	var nearest: Node
	var nearest_distance := 3.0
	for candidate: Node in get_tree().get_nodes_in_group("vehicles"):
		if not candidate.has_method("enter_vehicle"):
			continue
		var candidate_3d := candidate as Node3D
		if candidate_3d == null:
			continue
		var distance := global_position.distance_to(candidate_3d.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	if nearest != null:
		nearest.call("enter_vehicle", self)

func _set_vehicle(vehicle: Node3D) -> void:
	_is_in_vehicle = vehicle != null
	visible = not _is_in_vehicle
	set_physics_process(not _is_in_vehicle)
	if _is_in_vehicle:
		var vehicle_camera := vehicle.get_node_or_null("CameraPivot/Camera3D")
		if vehicle_camera is Camera3D:
			vehicle_camera.make_current()
	else:
		var player_camera := get_node_or_null("CameraPivot/Camera3D")
		if player_camera is Camera3D:
			player_camera.make_current()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_health_depleted(source: Node) -> void:
	set_physics_process(false)
	died.emit(source)
