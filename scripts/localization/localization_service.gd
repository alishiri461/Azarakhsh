extends Node
## Small offline localization service. Final copy and typography assets are separate.

signal locale_changed(locale_code: String)

const SUPPORTED_LOCALES := ["fa", "en"]
const STRINGS := {
	"en": {
		"game.title": "AZARAKHSH",
		"hud.interact": "E — Enter / Exit vehicle",
		"hud.controls": "WASD / Arrow Keys: Move   |   Space: Jump   |   Esc: Mouse",
		"hud.vehicle": "WASD: Drive   |   E: Exit",
		"hud.loading": "Loading...",
		"hud.health": "Health: %d / %d",
		"hud.cash": "Cash: $%d",
		"hud.wanted": "Wanted: %d / %d",
	},
	"fa": {
		"game.title": "آذرخش",
		"hud.interact": "E — ورود / خروج خودرو",
		"hud.controls": "WASD / کلیدهای جهت: حرکت   |   Space: پرش   |   Esc: نشانگر",
		"hud.vehicle": "WASD: رانندگی   |   E: خروج",
		"hud.loading": "در حال بارگذاری...",
		"hud.health": "سلامتی: %d / %d",
		"hud.cash": "پول: %d",
		"hud.wanted": "تحت تعقیب: %d / %d",
	},
}

var current_locale := "fa"

func _ready() -> void:
	TranslationServer.set_locale(current_locale)

func set_locale(locale_code: String) -> bool:
	if not SUPPORTED_LOCALES.has(locale_code):
		return false
	if current_locale == locale_code:
		return true
	current_locale = locale_code
	TranslationServer.set_locale(locale_code)
	locale_changed.emit(current_locale)
	return true

func tr_key(key: String) -> String:
	var locale_strings: Dictionary = STRINGS.get(current_locale, STRINGS["en"])
	return str(locale_strings.get(key, STRINGS["en"].get(key, key)))
