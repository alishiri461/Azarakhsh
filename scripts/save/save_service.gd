extends Node
## Versioned local save service with validation and atomic replacement.
## Never serialize live Nodes; persist plain, versioned data only.

signal save_completed(path: String)
signal save_failed(reason: String)
signal load_completed(data: Dictionary)
signal load_failed(reason: String)

const SAVE_PATH := "user://savegame.json"
const TEMP_PATH := "user://savegame.tmp"
const BACKUP_PATH := "user://savegame.bak"
const CURRENT_VERSION := 1

func save_game(payload: Dictionary) -> bool:
	var document := {
		"schema_version": CURRENT_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"data": payload.duplicate(true),
	}
	var encoded := JSON.stringify(document, "\t")
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		_emit_save_error("Cannot open temporary save file: %s" % error_string(FileAccess.get_open_error()))
		return false

	file.store_string(encoded)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_emit_save_error("Failed while writing save data: %s" % error_string(write_error))
		return false

	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	var absolute_temp := ProjectSettings.globalize_path(TEMP_PATH)
	var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)

	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			var remove_error := DirAccess.remove_absolute(absolute_backup)
			if remove_error != OK:
				_emit_save_error("Could not remove previous backup: %s" % error_string(remove_error))
				return false
		var backup_error := DirAccess.rename_absolute(absolute_save, absolute_backup)
		if backup_error != OK:
			_emit_save_error("Could not rotate previous save: %s" % error_string(backup_error))
			return false

	var replace_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if replace_error != OK:
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.rename_absolute(absolute_backup, absolute_save)
		_emit_save_error("Could not commit new save: %s" % error_string(replace_error))
		return false

	save_completed.emit(SAVE_PATH)
	return true

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		load_failed.emit("Save file does not exist.")
		return {}

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		load_failed.emit("Cannot open save file: %s" % error_string(FileAccess.get_open_error()))
		return {}

	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		load_failed.emit("Save file is not a valid JSON object.")
		return {}

	var document: Dictionary = parsed
	if int(document.get("schema_version", -1)) != CURRENT_VERSION:
		load_failed.emit("Unsupported save schema version.")
		return {}
	if not document.get("data") is Dictionary:
		load_failed.emit("Save payload is missing or invalid.")
		return {}

	var data: Dictionary = document["data"]
	load_completed.emit(data)
	return data.duplicate(true)

func _emit_save_error(reason: String) -> void:
	save_failed.emit(reason)
	push_error(reason)
