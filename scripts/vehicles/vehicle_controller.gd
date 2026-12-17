class_name VehicleController
extends CharacterBody3D
## Lightweight arcade vehicle controller for the first gameplay greybox.

@export_range(5.0, 40.0, 0.5) var max_forward_speed := 22.0
@export_range(2.0, 20.0, 0.5) var reverse_speed := 7.0
@export_range(1.0, 20.0, 0.5) var acceleration := 8.0
@export_range(1.0, 30.0, 0.5) var braking := 14.0
@export_range(0.2, 4.0, 0.1) var steering_rate := 1.5

@onready var seat_marker: Marker3D = $SeatMarker
@onready var exit_marker: Marker3D = $ExitMarker
@onready var camera_pivot: Node3D = $CameraPivot

var _driver: CharacterBody3D
var _speed := 0.0
var _entered_physics_frame := -1
var _input_router: Node
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
@export_range(0.1, 1.0, 0.05) var mouse_sensitivity := 0.003
@export_range(0.5, 5.0, 0.1) var stick_look_speed := 2.2

func _ready() -> void:
	add_to_group("vehicles")
	_input_router = get_tree().root.find_child("InputRouter", true, false)

func _unhandled_input(event: InputEvent) -> void:
	if _driver != null and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_camera_delta(event.relative)

func _physics_process(delta: float) -> void:
	if _driver == null:
		_speed = move_toward(_speed, 0.0, braking * 0.35 * delta)
	else:
		_update_driver_input(delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	var forward := -global_basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	move_and_slide()

func _update_driver_input(delta: float) -> void:
	_update_camera_from_controller(delta)
	var accelerate_input := _get_action_strength("vehicle_accelerate")
	var brake_input := _get_action_strength("vehicle_brake")
	var steering_input := 0.0
	if _input_router != null and _input_router.has_method("get_vehicle_steer"):
		steering_input = float(_input_router.call("get_vehicle_steer"))
	else:
		steering_input = Input.get_action_strength("vehicle_steer_right") - Input.get_action_strength("vehicle_steer_left")

	if accelerate_input > 0.0:
		_speed = move_toward(_speed, max_forward_speed * accelerate_input, acceleration * delta)
	elif brake_input > 0.0:
		if _speed > 0.5:
			_speed = move_toward(_speed, 0.0, braking * brake_input * delta)
		else:
			_speed = move_toward(_speed, -reverse_speed * brake_input, acceleration * 0.6 * delta)
	else:
		_speed = move_toward(_speed, 0.0, acceleration * 0.18 * delta)

	if absf(_speed) > 0.2:
		rotate_y(-steering_input * steering_rate * delta * signf(_speed))

	if Engine.get_physics_frames() > _entered_physics_frame and _is_action_just_pressed("interact"):
		exit_vehicle()

func _update_camera_from_controller(delta: float) -> void:
	if _input_router == null:
		return
	var look_vector: Vector2 = _input_router.call("get_look_vector")
	camera_pivot.rotate_y(-look_vector.x * stick_look_speed * delta)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - look_vector.y * stick_look_speed * delta,
		deg_to_rad(-35.0),
		deg_to_rad(20.0)
	)
	var touch_delta: Vector2 = _input_router.call("consume_look_delta")
	_apply_camera_delta(touch_delta)

func _apply_camera_delta(delta: Vector2) -> void:
	camera_pivot.rotate_y(-delta.x * mouse_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - delta.y * mouse_sensitivity,
		deg_to_rad(-35.0),
		deg_to_rad(20.0)
	)

func _get_action_strength(action_name: String) -> float:
	if _input_router != null and _input_router.has_method("get_action_strength"):
		return float(_input_router.call("get_action_strength", action_name))
	return Input.get_action_strength(action_name)

func _is_action_just_pressed(action_name: String) -> bool:
	if _input_router != null and _input_router.has_method("is_action_just_pressed"):
		return bool(_input_router.call("is_action_just_pressed", action_name))
	return Input.is_action_just_pressed(action_name)

func enter_vehicle(player: CharacterBody3D) -> void:
	if _driver != null or not player.has_method("_set_vehicle"):
		return
	_driver = player
	_entered_physics_frame = Engine.get_physics_frames()
	player.call("_set_vehicle", self)
	player.global_position = seat_marker.global_position

func exit_vehicle() -> void:
	if _driver == null:
		return
	var exiting_player := _driver
	_driver = null
	_speed *= 0.6
	exiting_player.global_position = exit_marker.global_position
	exiting_player.call("_set_vehicle", null)

func get_speed_kph() -> float:
	return absf(_speed) * 3.6

func get_save_state() -> Dictionary:
	return {
		"position": [global_position.x, global_position.y, global_position.z],
		"rotation_y": rotation.y,
		"speed": _speed,
	}

func restore_save_state(data: Dictionary) -> bool:
	var position_data: Variant = data.get("position", [])
	if not (position_data is Array) or position_data.size() != 3:
		return false
	var x := float(position_data[0])
	var y := float(position_data[1])
	var z := float(position_data[2])
	var saved_yaw := float(data.get("rotation_y", 0.0))
	var saved_speed := float(data.get("speed", 0.0))
	if not is_finite(x) or not is_finite(y) or not is_finite(z) or not is_finite(saved_yaw) or not is_finite(saved_speed):
		return false
	if absf(x) > 100000.0 or absf(y) > 100000.0 or absf(z) > 100000.0:
		return false
	global_position = Vector3(x, y, z)
	rotation.y = wrapf(saved_yaw, -PI, PI)
	_speed = clampf(saved_speed, -reverse_speed, max_forward_speed)
	return true
