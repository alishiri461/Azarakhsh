extends CanvasLayer
## Lightweight gameplay HUD. It observes services and does not own their state.

var _title_label: Label
var _help_label: Label
var _fps_label: Label
var _health_label: Label
var _wallet_label: Label
var _wanted_label: Label
var _localization_service: Node

func _ready() -> void:
	_build_ui()
	_bind_services()
	_refresh_text()

func _process(_delta: float) -> void:
	if _fps_label != null:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_title_label = Label.new()
	_title_label.position = Vector2(24, 20)
	_title_label.add_theme_font_size_override("font_size", 22)
	root.add_child(_title_label)

	_help_label = Label.new()
	_help_label.position = Vector2(24, 56)
	_help_label.add_theme_font_size_override("font_size", 14)
	root.add_child(_help_label)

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
	_localization_service = tree_root.find_child("LocalizationService", true, false)

	if _localization_service != null:
		_localization_service.connect("locale_changed", _on_locale_changed)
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

func _get_text(key: String) -> String:
	if _localization_service == null:
		return key
	return str(_localization_service.call("tr_key", key))

func _refresh_text() -> void:
	_title_label.text = "%s  |  FOUNDATION GREYBOX" % _get_text("game.title")
	_help_label.text = _get_text("hud.controls")

func _on_locale_changed(_locale_code: String) -> void:
	_refresh_text()

func _on_balance_changed(new_balance: int, _delta: int) -> void:
	_wallet_label.text = _get_text("hud.cash") % new_balance

func _on_wanted_level_changed(_previous: int, current: int) -> void:
	_wanted_label.text = _get_text("hud.wanted") % [current, 3]

func _on_health_changed(current: float, maximum: float) -> void:
	_health_label.text = _get_text("hud.health") % [roundi(current), roundi(maximum)]
