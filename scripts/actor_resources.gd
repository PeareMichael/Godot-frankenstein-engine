extends Node
## Actor-owned, session-only resource ledger shared by player and future AI actors.

var counts: Dictionary = {"wood": 0, "raw_fish": 0, "cooked_fish": 0}

func add(resource: String, amount: int = 1) -> void:
	if counts.has(resource) and amount > 0:
		counts[resource] = int(counts[resource]) + amount

func has(resource: String, amount: int = 1) -> bool:
	return counts.has(resource) and amount >= 0 and int(counts[resource]) >= amount

func remove(resource: String, amount: int = 1) -> bool:
	if not has(resource, amount):
		return false
	counts[resource] = int(counts[resource]) - amount
	return true

func get_count(resource: String) -> int:
	return int(counts.get(resource, 0))
