extends Control
## Android touch adapter. Sends semantic input to InputRouter; no gameplay rules live here.

const STICK_RADIUS := 76.0

var _router: Node
var _move_touch_index := -1
var _look_touch_index := -1
var _move_vector := Vector2.ZERO
var _buttons: Dictionary = {}

func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not visible:
		return
	_router = get_tree().root.find_child("InputRouter", true, false)
	resized.connect(_layout_controls)
	_create_action_button("interact", "E", Vector2(-110, -285))
	_create_action_button("jump", "JUMP", Vector2(-110, -165))
	_create_action_button("run", "RUN", Vector2(-220, -165))
	_create_action_button("vehicle_accelerate", "GAS", Vector2(-220, -285))
	_create_action_button("vehicle_brake", "BRAKE", Vector2(-330, -285))
	_layout_controls()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _router != null:
		for action_name: String in _buttons:
			_router.call("set_virtual_action", action_name, false)
		_router.call("set_virtual_axis", "move", Vector2.ZERO)
		_router.call("set_virtual_axis", "steer", Vector2.ZERO)
		_move_touch_index = -1
		_look_touch_index = -1
		_move_vector = Vector2.ZERO
		queue_redraw()

func _layout_controls() -> void:
	var viewport_size := get_viewport_rect().size
	for action_name: String in _buttons:
		var button: Button = _buttons[action_name]
		var offset: Vector2 = button.get_meta("layout_offset")
		button.position = viewport_size + offset
	queue_redraw()

func _create_action_button(action_name: String, caption: String, offset: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(96, 76)
	button.position = get_viewport_rect().size + offset
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(1.0, 1.0, 1.0, 0.78)
	button.set_meta("layout_offset", offset)
	button.button_down.connect(_on_action_button_down.bind(action_name))
	button.button_up.connect(_on_action_button_up.bind(action_name))
	add_child(button)
	_buttons[action_name] = button

func _on_action_button_down(action_name: String) -> void:
	if _router != null:
		_router.call("set_virtual_action", action_name, true)

func _on_action_button_up(action_name: String) -> void:
	if _router != null:
		_router.call("set_virtual_action", action_name, false)

func _gui_input(event: InputEvent) -> void:
	if _router == null:
		return
	var viewport_size := get_viewport_rect().size

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if touch.position.x < viewport_size.x * 0.48 and touch.position.y > viewport_size.y * 0.52:
				_move_touch_index = touch.index
				_update_move(touch.position, viewport_size)
				accept_event()
			elif touch.position.x >= viewport_size.x * 0.48 and touch.position.y < viewport_size.y * 0.76:
				_look_touch_index = touch.index
				accept_event()
		else:
			if touch.index == _move_touch_index:
				_move_touch_index = -1
				_move_vector = Vector2.ZERO
				_router.call("set_virtual_axis", "move", Vector2.ZERO)
				_router.call("set_virtual_axis", "steer", Vector2.ZERO)
				queue_redraw()
				accept_event()
			if touch.index == _look_touch_index:
				_look_touch_index = -1
				accept_event()

	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _move_touch_index:
			_update_move(drag.position, viewport_size)
			accept_event()
		elif drag.index == _look_touch_index:
			_router.call("add_look_delta", drag.relative)
			accept_event()

func _update_move(position: Vector2, viewport_size: Vector2) -> void:
	var center := Vector2(118.0, viewport_size.y - 138.0)
	_move_vector = ((position - center) / STICK_RADIUS).limit_length(1.0)
	_router.call("set_virtual_axis", "move", _move_vector)
	_router.call("set_virtual_axis", "steer", _move_vector)
	queue_redraw()

func _draw() -> void:
	if not visible:
		return
	var center := Vector2(118.0, size.y - 138.0)
	draw_circle(center, STICK_RADIUS, Color(0.08, 0.1, 0.14, 0.28))
	draw_arc(center, STICK_RADIUS, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.5), 2.0)
	draw_circle(center + _move_vector * 42.0, 25.0, Color(0.8, 0.88, 1.0, 0.55))
