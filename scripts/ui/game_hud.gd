extends CanvasLayer
## Lightweight gameplay HUD. It observes services and does not own their state.

var _fps_label: Label
var _health_label: Label
var _wallet_label: Label
var _wanted_label: Label

func _ready() -> void:
	_build_ui()
	_bind_services()

func _process(_delta: float) -> void:
	if _fps_label != null:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var title := Label.new()
	title.text = "AZARAKHSH  |  FOUNDATION GREYBOX"
	title.position = Vector2(24, 20)
	title.add_theme_font_size_override("font_size", 22)
	root.add_child(title)

	var help := Label.new()
	help.text = "WASD / Stick: Move  |  Shift: Run  |  Space: Jump  |  E: Enter/Exit  |  Mouse / Right Stick: Camera"
	help.position = Vector2(24, 56)
	help.add_theme_font_size_override("font_size", 14)
	root.add_child(help)

	_health_label = _make_status_label(root, Vector2(24, 92))
	_wallet_label = _make_status_label(root, Vector2(24, 118))
	_wanted_label = _make_status_label(root, Vector2(24, 144))
	_fps_label = _make_status_label(root, Vector2(24, 170))

func _make_status_label(parent: Control, label_position: Vector2) -> Label:
	var label := Label.new()
	label.position = label_position
	label.add_theme_font_size_override("font_size", 14)
	parent.add_child(label)
	return label

func _bind_services() -> void:
	var tree_root := get_tree().root
	var wallet: Node = tree_root.find_child("WalletService", true, false)
	var wanted: Node = tree_root.find_child("WantedManager", true, false)
	var player: Node = tree_root.find_child("Player", true, false)

	if wallet != null:
		wallet.connect("balance_changed", _on_balance_changed)
		_on_balance_changed(int(wallet.get("balance")), 0)
	if wanted != null:
		wanted.connect("wanted_level_changed", _on_wanted_level_changed)
		_on_wanted_level_changed(0, int(wanted.get("level")))
	if player != null:
		var health: Node = player.get_node_or_null("HealthComponent")
		if health != null:
			health.connect("health_changed", _on_health_changed)
			_on_health_changed(float(health.get("current_health")), float(health.get("maximum_health")))

func _on_balance_changed(new_balance: int, _delta: int) -> void:
	_wallet_label.text = "Cash: $%d" % new_balance

func _on_wanted_level_changed(_previous: int, current: int) -> void:
	_wanted_label.text = "Wanted: %d / 3" % current

func _on_health_changed(current: float, maximum: float) -> void:
	_health_label.text = "Health: %d / %d" % [roundi(current), roundi(maximum)]
