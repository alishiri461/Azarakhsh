extends CanvasLayer
## Lightweight debug HUD. Production touch controls and final art are separate tasks.

var _fps_label: Label

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var title := Label.new()
	title.text = "AZARAKHSH  |  FOUNDATION GREYBOX"
	title.position = Vector2(24, 20)
	title.add_theme_font_size_override("font_size", 22)
	root.add_child(title)

	var help := Label.new()
	help.text = "WASD: Move  |  Shift: Run  |  Space: Jump  |  E: Enter/Exit  |  Mouse: Camera"
	help.position = Vector2(24, 56)
	help.add_theme_font_size_override("font_size", 14)
	root.add_child(help)

	_fps_label = Label.new()
	_fps_label.position = Vector2(24, 82)
	_fps_label.add_theme_font_size_override("font_size", 14)
	root.add_child(_fps_label)

func _process(_delta: float) -> void:
	if _fps_label != null:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
