extends Node
## Versioned local save service with bounded reads, backup recovery and atomic replacement.
## Never serialize live Nodes; persist plain, versioned data only.

signal save_completed(path: String)
signal save_failed(reason: String)
signal load_completed(data: Dictionary)
signal load_failed(reason: String)

const SAVE_PATH := "user://savegame.json"
const TEMP_PATH := "user://savegame.tmp"
const BACKUP_PATH := "user://savegame.bak"
const CORRUPT_PATH := "user://savegame.corrupt"
const CURRENT_VERSION := 1
const MAX_SAVE_BYTES := 2 * 1024 * 1024

func save_game(payload: Dictionary) -> bool:
	var document := {
		"schema_version": CURRENT_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"data": payload.duplicate(true),
	}
	var encoded := JSON.stringify(document, "\t")
	if encoded.is_empty() or encoded.to_utf8_buffer().size() > MAX_SAVE_BYTES:
		_emit_save_error("Save payload is empty or exceeds the configured size limit.")
		return false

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
	var absolute_corrupt := ProjectSettings.globalize_path(CORRUPT_PATH)

	if FileAccess.file_exists(SAVE_PATH):
		var primary_is_valid := not _read_valid_document(SAVE_PATH).is_empty()
		if primary_is_valid:
			if FileAccess.file_exists(BACKUP_PATH):
				var remove_backup_error := DirAccess.remove_absolute(absolute_backup)
				if remove_backup_error != OK:
					_emit_save_error("Could not rotate the previous backup: %s" % error_string(remove_backup_error))
					return false
			var backup_error := DirAccess.rename_absolute(absolute_save, absolute_backup)
			if backup_error != OK:
				_emit_save_error("Could not preserve the previous save: %s" % error_string(backup_error))
				return false
		else:
			if FileAccess.file_exists(CORRUPT_PATH):
				var remove_corrupt_error := DirAccess.remove_absolute(absolute_corrupt)
				if remove_corrupt_error != OK:
					_emit_save_error("Could not remove the previous corrupt-save copy.")
					return false
			var quarantine_error := DirAccess.rename_absolute(absolute_save, absolute_corrupt)
			if quarantine_error != OK:
				_emit_save_error("Could not quarantine the corrupt primary save.")
				return false

	var replace_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if replace_error != OK:
		if not FileAccess.file_exists(SAVE_PATH):
			if FileAccess.file_exists(BACKUP_PATH):
				DirAccess.rename_absolute(absolute_backup, absolute_save)
			elif FileAccess.file_exists(CORRUPT_PATH):
				DirAccess.rename_absolute(absolute_corrupt, absolute_save)
		_emit_save_error("Could not commit new save: %s" % error_string(replace_error))
		return false

	save_completed.emit(SAVE_PATH)
	return true

func load_game() -> Dictionary:
	var document := _read_valid_document(SAVE_PATH)
	if document.is_empty() and FileAccess.file_exists(BACKUP_PATH):
		document = _read_valid_document(BACKUP_PATH)
		if not document.is_empty():
			push_warning("Primary save is invalid; recovered the previous backup.")

	if document.is_empty():
		load_failed.emit("No valid primary or backup save was found.")
		return {}

	var data: Dictionary = document["data"]
	load_completed.emit(data)
	return data.duplicate(true)

func _read_valid_document(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	if file.get_length() <= 0 or file.get_length() > MAX_SAVE_BYTES:
		file.close()
		return {}

	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return {}

	var document: Dictionary = parsed
	if int(document.get("schema_version", -1)) != CURRENT_VERSION:
		return {}
	if not (document.get("data") is Dictionary):
		return {}
	if int(document.get("saved_at_unix", -1)) <= 0:
		return {}

	return document

func _emit_save_error(reason: String) -> void:
	save_failed.emit(reason)
	push_error(reason)
