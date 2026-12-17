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

var _driver: CharacterBody3D
var _speed := 0.0
var _entered_physics_frame := -1
var _input_router: Node
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))

func _ready() -> void:
	add_to_group("vehicles")
	_input_router = get_tree().root.find_child("InputRouter", true, false)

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
