extends Control
## Keyboard, gamepad and Android TV remote-friendly main menu.

const GAMEPLAY_SCENE := preload("res://scenes/bootstrap/game_root.tscn")
const SETTINGS_PATH := "user://settings.cfg"

var _locale := "fa"
var _start_button: Button
var _locale_button: Button
var _exit_button: Button

func _ready() -> void:
	_load_locale()
	_build_ui()
	_refresh_labels()
	_start_button.call_deferred("grab_focus")

func _load_locale() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		var saved_locale := str(settings.get_value("localization", "locale", "fa"))
		if saved_locale in ["fa", "en"]:
			_locale = saved_locale
	TranslationServer.set_locale(_locale)

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = Color(0.035, 0.045, 0.065, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 420)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "AZARAKHSH"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "CITY WITHOUT LAW"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	layout.add_child(subtitle)

	_start_button = _make_button(layout)
	_locale_button = _make_button(layout)
	_exit_button = _make_button(layout)

	_start_button.pressed.connect(_start_game)
	_locale_button.pressed.connect(_toggle_locale)
	_exit_button.pressed.connect(_exit_game)

func _make_button(parent: VBoxContainer) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 58)
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	return button

func _refresh_labels() -> void:
	if _locale == "fa":
		_start_button.text = "شروع بازی"
		_locale_button.text = "زبان: فارسی"
		_exit_button.text = "خروج"
	else:
		_start_button.text = "Start Game"
		_locale_button.text = "Language: English"
		_exit_button.text = "Exit"

func _toggle_locale() -> void:
	_locale = "en" if _locale == "fa" else "fa"
	var settings := ConfigFile.new()
	settings.set_value("localization", "locale", _locale)
	var save_error := settings.save(SETTINGS_PATH)
	if save_error != OK:
		push_warning("Could not save language preference: %s" % error_string(save_error))
	TranslationServer.set_locale(_locale)
	_refresh_labels()
	_locale_button.grab_focus()

func _start_game() -> void:
	get_tree().change_scene_to_packed(GAMEPLAY_SCENE)

func _exit_game() -> void:
	get_tree().quit()
