extends Node
## Owns pause transitions and keeps pause UI responsive while the SceneTree is paused.

const PAUSE_MENU_SCENE := preload("res://scenes/ui/pause_menu.tscn")
const MAIN_MENU_PATH := "res://scenes/menus/main_menu.tscn"

var _menu: Node
var _menu_overlay: Control
var _input_router: Node
var _is_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_input_router = get_tree().root.find_child("InputRouter", true, false)
	var menu_layer := PAUSE_MENU_SCENE.instantiate()
	menu_layer.name = "PauseMenu"
	add_child(menu_layer)
	_menu = menu_layer.get_node("PauseOverlay")
	_menu_overlay = _menu as Control
	_menu.connect("resume_requested", _resume)
	_menu.connect("restart_requested", _restart)
	_menu.connect("main_menu_requested", _return_to_main_menu)
	_menu.call("set_menu_visible", false)

func _process(_delta: float) -> void:
	if _input_router == null:
		return
	if bool(_input_router.call("is_action_just_pressed", "pause")):
		if _is_paused:
			_resume()
		else:
			_pause()

func _pause() -> void:
	if _is_paused:
		return
	_is_paused = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_menu.call("set_menu_visible", true)

func _resume() -> void:
	if not _is_paused:
		return
	_is_paused = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_menu.call("set_menu_visible", false)

func _restart() -> void:
	get_tree().paused = false
	_is_paused = false
	get_tree().reload_current_scene()

func _return_to_main_menu() -> void:
	get_tree().paused = false
	_is_paused = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
