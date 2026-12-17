extends Node
## Offline Persian/English dictionary with a persistent locale preference.

signal locale_changed(locale_code: String)

const SETTINGS_PATH := "user://settings.cfg"
const SUPPORTED_LOCALES := ["fa", "en"]
const STRINGS := {
	"en": {
		"game.title": "AZARAKHSH",
		"hud.interact": "E — Enter / Exit vehicle",
		"hud.controls": "WASD: Move  |  Shift: Run  |  Space: Jump  |  E: Interact  |  Mouse1/RB: Fire  |  Esc/Start: Pause",
		"hud.vehicle": "WASD: Drive   |   E: Exit",
		"hud.loading": "Loading...",
		"hud.health": "Health: %d / %d",
		"hud.cash": "Cash: $%d",
		"hud.wanted": "Wanted: %d / %d",
	},
	"fa": {
		"game.title": "آذرخش",
		"hud.interact": "E — ورود / خروج خودرو",
		"hud.controls": "WASD: حرکت  |  Shift: دویدن  |  Space: پرش  |  E: تعامل  |  Mouse1/RB: شلیک  |  Esc/Start: توقف",
		"hud.vehicle": "WASD: رانندگی   |   E: خروج",
		"hud.loading": "در حال بارگذاری...",
		"hud.health": "سلامتی: %d / %d",
		"hud.cash": "پول: %d",
		"hud.wanted": "تحت تعقیب: %d / %d",
	},
}

var current_locale := "fa"

func _ready() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		var saved_locale := str(settings.get_value("localization", "locale", "fa"))
		if SUPPORTED_LOCALES.has(saved_locale):
			current_locale = saved_locale
	TranslationServer.set_locale(current_locale)

func set_locale(locale_code: String) -> bool:
	if not SUPPORTED_LOCALES.has(locale_code):
		return false
	if current_locale == locale_code:
		return true

	var settings := ConfigFile.new()
	settings.set_value("localization", "locale", locale_code)
	var save_error := settings.save(SETTINGS_PATH)
	if save_error != OK:
		push_warning("Could not persist locale preference: %s" % error_string(save_error))
		return false

	current_locale = locale_code
	TranslationServer.set_locale(locale_code)
	locale_changed.emit(current_locale)
	return true

func tr_key(key: String) -> String:
	var locale_strings: Dictionary = STRINGS.get(current_locale, STRINGS["en"])
	return str(locale_strings.get(key, STRINGS["en"].get(key, key)))
