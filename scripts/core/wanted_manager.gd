extends Node
## Small local wanted-level state machine. Police pursuit AI is a separate system.

signal wanted_level_changed(previous_level: int, current_level: int)
signal wanted_cleared

@export_range(1, 3, 1) var maximum_level := 3
@export_range(5.0, 600.0, 1.0) var decay_delay_seconds := 30.0
@export_range(5.0, 300.0, 1.0) var decay_interval_seconds := 20.0

var level := 0
var _time_until_decay := 0.0

func raise_wanted(amount: int = 1) -> int:
	if amount <= 0:
		return level
	var previous := level
	level = maximum_level if amount >= maximum_level - level else level + amount
	_time_until_decay = decay_delay_seconds
	if level != previous:
		wanted_level_changed.emit(previous, level)
	return level

func restore_level(value: int) -> bool:
	if value < 0 or value > maximum_level:
		return false
	var previous := level
	level = value
	_time_until_decay = decay_delay_seconds if level > 0 else 0.0
	if level != previous:
		wanted_level_changed.emit(previous, level)
		if level == 0:
			wanted_cleared.emit()
	return true

func clear_wanted() -> void:
	if level == 0:
		return
	var previous := level
	level = 0
	_time_until_decay = 0.0
	wanted_level_changed.emit(previous, level)
	wanted_cleared.emit()

func _process(delta: float) -> void:
	if level <= 0:
		return
	_time_until_decay -= delta
	if _time_until_decay > 0.0:
		return
	var previous := level
	level = maxi(0, level - 1)
	_time_until_decay = decay_interval_seconds
	wanted_level_changed.emit(previous, level)
	if level == 0:
		wanted_cleared.emit()
