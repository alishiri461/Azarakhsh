extends Control
## Pause overlay. Focus order follows VBoxContainer order for TV remotes/gamepads.

signal resume_requested
signal restart_requested
signal main_menu_requested

var _resume_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	visible = false

func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.72)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 340)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)

	var is_persian := TranslationServer.get_locale().begins_with("fa")
	var title := Label.new()
	title.text = "بازی متوقف شد" if is_persian else "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	layout.add_child(title)

	_resume_button = _make_button(layout, "ادامه" if is_persian else "Resume")
	var restart_button := _make_button(layout, "شروع مجدد" if is_persian else "Restart")
	var menu_button := _make_button(layout, "منوی اصلی" if is_persian else "Main Menu")

	_resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_main_menu_pressed)

func _make_button(parent: VBoxContainer, caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 54)
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	return button

func _on_resume_pressed() -> void:
	resume_requested.emit()

func _on_restart_pressed() -> void:
	restart_requested.emit()

func _on_main_menu_pressed() -> void:
	main_menu_requested.emit()

func set_menu_visible(value: bool) -> void:
	visible = value
	if value and _resume_button != null:
		_resume_button.call_deferred("grab_focus")

func focus_default() -> void:
	if _resume_button != null:
		_resume_button.grab_focus()
