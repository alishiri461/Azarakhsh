extends Node
## Normalizes keyboard, gamepad and virtual touch input into semantic actions.

const ACTIONS := {
	"move_forward": {"keys": [KEY_W, KEY_UP], "joy_axis": JOY_AXIS_LEFT_Y, "joy_sign": -1.0},
	"move_back": {"keys": [KEY_S, KEY_DOWN], "joy_axis": JOY_AXIS_LEFT_Y, "joy_sign": 1.0},
	"move_left": {"keys": [KEY_A, KEY_LEFT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": -1.0},
	"move_right": {"keys": [KEY_D, KEY_RIGHT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": 1.0},
	"look_left": {"joy_axis": JOY_AXIS_RIGHT_X, "joy_sign": -1.0},
	"look_right": {"joy_axis": JOY_AXIS_RIGHT_X, "joy_sign": 1.0},
	"look_up": {"joy_axis": JOY_AXIS_RIGHT_Y, "joy_sign": -1.0},
	"look_down": {"joy_axis": JOY_AXIS_RIGHT_Y, "joy_sign": 1.0},
	"jump": {"keys": [KEY_SPACE], "joy_button": JOY_BUTTON_A},
	"interact": {"keys": [KEY_E], "joy_button": JOY_BUTTON_X},
	"run": {"keys": [KEY_SHIFT], "joy_button": JOY_BUTTON_LEFT_STICK},
	"vehicle_accelerate": {"keys": [KEY_W, KEY_UP], "joy_axis": JOY_AXIS_TRIGGER_RIGHT, "joy_sign": 1.0},
	"vehicle_brake": {"keys": [KEY_S, KEY_DOWN], "joy_axis": JOY_AXIS_TRIGGER_LEFT, "joy_sign": 1.0},
	"vehicle_steer_left": {"keys": [KEY_A, KEY_LEFT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": -1.0},
	"vehicle_steer_right": {"keys": [KEY_D, KEY_RIGHT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": 1.0},
	"pause": {"keys": [KEY_ESCAPE, KEY_BACK], "joy_button": JOY_BUTTON_START},
}

var _virtual_actions: Dictionary = {}
var _virtual_just_pressed: Dictionary = {}
var _virtual_axes: Dictionary = {}
var _look_delta := Vector2.ZERO

func _ready() -> void:
	_configure_actions()

func _configure_actions() -> void:
	for action_name: String in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name, 0.2)
		var definition: Dictionary = ACTIONS[action_name]
		for keycode in definition.get("keys", []):
			var event := InputEventKey.new()
			event.physical_keycode = int(keycode)
			if not _has_matching_event(action_name, event):
				InputMap.action_add_event(action_name, event)
		if definition.has("joy_button"):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = int(definition["joy_button"])
			if not _has_matching_event(action_name, button_event):
				InputMap.action_add_event(action_name, button_event)
		if definition.has("joy_axis"):
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = int(definition["joy_axis"])
			axis_event.axis_value = float(definition.get("joy_sign", 1.0))
			if not _has_matching_event(action_name, axis_event):
				InputMap.action_add_event(action_name, axis_event)

func _has_matching_event(action_name: String, candidate: InputEvent) -> bool:
	for existing: InputEvent in InputMap.action_get_events(action_name):
		if existing.as_text() == candidate.as_text():
			return true
	return false

func set_virtual_action(action_name: String, pressed: bool) -> void:
	if not ACTIONS.has(action_name):
		push_warning("Unknown virtual input action: %s" % action_name)
		return
	if pressed and not bool(_virtual_actions.get(action_name, false)):
		_virtual_just_pressed[action_name] = true
	_virtual_actions[action_name] = pressed

func set_virtual_axis(axis_name: String, value: Vector2) -> void:
	if axis_name in ["move", "look", "steer"]:
		_virtual_axes[axis_name] = value.limit_length(1.0)

func add_look_delta(delta: Vector2) -> void:
	_look_delta += delta

func consume_look_delta() -> Vector2:
	var result := _look_delta
	_look_delta = Vector2.ZERO
	return result

func get_move_vector() -> Vector2:
	var physical := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return (physical + Vector2(_virtual_axes.get("move", Vector2.ZERO))).limit_length(1.0)

func get_look_vector() -> Vector2:
	var physical := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	return (physical + Vector2(_virtual_axes.get("look", Vector2.ZERO))).limit_length(1.0)

func get_vehicle_steer() -> float:
	var physical := Input.get_action_strength("vehicle_steer_right") - Input.get_action_strength("vehicle_steer_left")
	var virtual: Vector2 = _virtual_axes.get("steer", Vector2.ZERO)
	return clampf(physical + virtual.x, -1.0, 1.0)

func get_action_strength(action_name: String) -> float:
	var physical := Input.get_action_strength(action_name) if InputMap.has_action(action_name) else 0.0
	return maxf(physical, 1.0 if bool(_virtual_actions.get(action_name, false)) else 0.0)

func is_action_pressed(action_name: String) -> bool:
	return get_action_strength(action_name) > 0.0

func is_action_just_pressed(action_name: String) -> bool:
	return Input.is_action_just_pressed(action_name) or bool(_virtual_just_pressed.get(action_name, false))

func _process(_delta: float) -> void:
	_virtual_just_pressed.clear()
