extends Node
## Maps keyboard, gamepad and virtual touch input to shared semantic actions.
## Gameplay code reads Input actions; platform-specific UI never owns game rules.

const ACTIONS := {
	"move_forward": {"keys": [KEY_W, KEY_UP], "joy_axis": JOY_AXIS_LEFT_Y, "joy_sign": -1.0},
	"move_back": {"keys": [KEY_S, KEY_DOWN], "joy_axis": JOY_AXIS_LEFT_Y, "joy_sign": 1.0},
	"move_left": {"keys": [KEY_A, KEY_LEFT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": -1.0},
	"move_right": {"keys": [KEY_D, KEY_RIGHT], "joy_axis": JOY_AXIS_LEFT_X, "joy_sign": 1.0},
	"jump": {"keys": [KEY_SPACE], "joy_button": JOY_BUTTON_A},
	"interact": {"keys": [KEY_E], "joy_button": JOY_BUTTON_X},
	"vehicle_accelerate": {"keys": [KEY_W, KEY_UP], "joy_axis": JOY_AXIS_TRIGGER_RIGHT, "joy_sign": 1.0},
	"vehicle_brake": {"keys": [KEY_S, KEY_DOWN], "joy_axis": JOY_AXIS_TRIGGER_LEFT, "joy_sign": 1.0},
	"vehicle_steer_left": {"keys": [KEY_A, KEY_LEFT]},
	"vehicle_steer_right": {"keys": [KEY_D, KEY_RIGHT]},
	"pause": {"keys": [KEY_ESCAPE, KEY_BACK], "joy_button": JOY_BUTTON_START},
}

var _virtual_actions: Dictionary = {}
var _virtual_axes: Dictionary = {}

func _ready() -> void:
	_configure_actions()

func _configure_actions() -> void:
	for action_name: String in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name, 0.2)
		var definition: Dictionary = ACTIONS[action_name]
		for keycode: Key in definition.get("keys", []):
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			if not _has_matching_event(action_name, event):
				InputMap.action_add_event(action_name, event)
		if definition.has("joy_button"):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = definition["joy_button"]
			if not _has_matching_event(action_name, button_event):
				InputMap.action_add_event(action_name, button_event)
		if definition.has("joy_axis"):
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = definition["joy_axis"]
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
	_virtual_actions[action_name] = pressed

func set_virtual_axis(axis_name: String, value: Vector2) -> void:
	if axis_name in ["move", "look", "steer"]:
		_virtual_axes[axis_name] = value.limit_length(1.0)

func get_move_vector() -> Vector2:
	var keyboard_or_pad := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var virtual: Vector2 = _virtual_axes.get("move", Vector2.ZERO)
	return (keyboard_or_pad + virtual).limit_length(1.0)

func get_action_strength(action_name: String) -> float:
	var physical := Input.get_action_strength(action_name) if InputMap.has_action(action_name) else 0.0
	return maxf(physical, 1.0 if bool(_virtual_actions.get(action_name, false)) else 0.0)

func is_action_pressed(action_name: String) -> bool:
	return get_action_strength(action_name) > 0.0

func is_action_just_pressed(action_name: String) -> bool:
	var current := bool(_virtual_actions.get(action_name, false))
	var previous := bool(_virtual_actions.get("%s_previous" % action_name, false))
	return Input.is_action_just_pressed(action_name) or (current and not previous)

func _process(_delta: float) -> void:
	for action_name: String in ACTIONS:
		_virtual_actions["%s_previous" % action_name] = bool(_virtual_actions.get(action_name, false))
