class_name HealthComponent
extends Node
## Reusable health state. Damage sources are optional context, never trusted identifiers.

signal health_changed(current_health: float, maximum_health: float)
signal damaged(amount: float, source: Node)
signal healed(amount: float)
signal died(source: Node)

@export_range(1.0, 10000.0, 1.0) var maximum_health := 100.0

var current_health: float

func _ready() -> void:
	current_health = maximum_health
	health_changed.emit(current_health, maximum_health)

func apply_damage(amount: float, source: Node = null) -> bool:
	if not is_finite(amount) or amount <= 0.0 or is_dead():
		return false
	var applied := minf(amount, current_health)
	current_health = maxf(0.0, current_health - applied)
	damaged.emit(applied, source)
	health_changed.emit(current_health, maximum_health)
	if is_dead():
		died.emit(source)
	return true

func heal(amount: float) -> bool:
	if not is_finite(amount) or amount <= 0.0 or is_dead():
		return false
	var previous := current_health
	current_health = minf(maximum_health, current_health + amount)
	var applied := current_health - previous
	if applied <= 0.0:
		return false
	healed.emit(applied)
	health_changed.emit(current_health, maximum_health)
	return true

func set_health(value: float) -> void:
	if not is_finite(value):
		return
	var was_alive := not is_dead()
	current_health = clampf(value, 0.0, maximum_health)
	health_changed.emit(current_health, maximum_health)
	if was_alive and is_dead():
		died.emit(null)

func is_dead() -> bool:
	return current_health <= 0.0
