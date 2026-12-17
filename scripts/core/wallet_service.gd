extends Node
## Offline currency ledger. All balance mutations pass through this service.

signal balance_changed(new_balance: int, delta: int)
signal transaction_rejected(reason: String)

@export_range(0, 2147483647, 1) var starting_balance := 0
@export_range(0, 2147483647, 1) var maximum_balance := 2147483647

var balance: int

func _ready() -> void:
	balance = clampi(starting_balance, 0, maximum_balance)

func add_money(amount: int) -> bool:
	if amount <= 0:
		transaction_rejected.emit("Credit amount must be positive.")
		return false
	if amount > maximum_balance - balance:
		transaction_rejected.emit("Wallet balance limit would be exceeded.")
		return false
	balance += amount
	balance_changed.emit(balance, amount)
	return true

func spend_money(amount: int) -> bool:
	if amount <= 0:
		transaction_rejected.emit("Debit amount must be positive.")
		return false
	if amount > balance:
		transaction_rejected.emit("Insufficient funds.")
		return false
	balance -= amount
	balance_changed.emit(balance, -amount)
	return true

func set_balance(value: int) -> bool:
	if value < 0 or value > maximum_balance:
		transaction_rejected.emit("Requested balance is outside the permitted range.")
		return false
	var delta := value - balance
	balance = value
	if delta != 0:
		balance_changed.emit(balance, delta)
	return true
