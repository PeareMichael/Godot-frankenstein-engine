extends Node
## Data-defined actor inventory shared by player and autonomous actors.

const ITEM_DEFINITIONS := {
	"wood": {"display_name": "Wood", "stackable": true, "edible": false, "hunger_restore": 0.0, "tool": false},
	"fruit": {"display_name": "Fruit", "stackable": true, "edible": true, "hunger_restore": 32.0, "hydration_restore": 0.0, "tool": false},
	"water": {"display_name": "Fresh Water", "stackable": true, "edible": true, "hunger_restore": 0.0, "hydration_restore": 38.0, "tool": false},
	"raw_fish": {"display_name": "Raw Fish", "stackable": true, "edible": true, "hunger_restore": 18.0, "tool": false},
	"cooked_fish": {"display_name": "Cooked Fish", "stackable": true, "edible": true, "hunger_restore": 42.0, "tool": false},
	"fishing_rod": {"display_name": "Fishing Rod", "stackable": false, "edible": false, "hunger_restore": 0.0, "tool": true},
	"sharpened_stick": {"display_name": "Sharpened Stick", "stackable": false, "edible": false, "hunger_restore": 0.0, "tool": true}
}

const MAX_STACK_SIZE := 99

var counts: Dictionary = {"wood": 0, "fruit": 0, "water": 0, "raw_fish": 0, "cooked_fish": 0, "fishing_rod": 0, "sharpened_stick": 0}

func can_add(resource: String, amount: int = 1) -> bool:
	if not ITEM_DEFINITIONS.has(resource) or amount <= 0:
		return false
	var current := int(counts.get(resource, 0))
	var maximum := MAX_STACK_SIZE if bool(ITEM_DEFINITIONS[resource]["stackable"]) else 1
	return current >= 0 and current <= maximum and current + amount <= maximum

func add(resource: String, amount: int = 1) -> bool:
	if not can_add(resource, amount):
		return false
	counts[resource] = int(counts.get(resource, 0)) + amount
	return true

func has(resource: String, amount: int = 1) -> bool:
	return ITEM_DEFINITIONS.has(resource) and amount >= 0 and int(counts.get(resource, 0)) >= amount

func remove(resource: String, amount: int = 1) -> bool:
	if amount <= 0 or not has(resource, amount):
		return false
	counts[resource] = int(counts.get(resource, 0)) - amount
	return true

func consume(resource: String, amount: int = 1) -> bool:
	if not bool(ITEM_DEFINITIONS.get(resource, {}).get("edible", false)):
		return false
	return remove(resource, amount)

func has_tool(resource: String) -> bool:
	return bool(ITEM_DEFINITIONS.get(resource, {}).get("tool", false)) and has(resource)

func get_count(resource: String) -> int:
	return int(counts.get(resource, 0))

func get_definition(resource: String) -> Dictionary:
	return ITEM_DEFINITIONS.get(resource, {}).duplicate(true)

func get_inventory_snapshot() -> Dictionary:
	return counts.duplicate(true)

func restore_inventory_snapshot(snapshot: Dictionary) -> void:
	var restored: Dictionary = {}
	for item_id in ITEM_DEFINITIONS.keys():
		var raw_amount: Variant = snapshot.get(item_id, 0)
		var amount := 0
		if raw_amount is int:
			amount = maxi(0, raw_amount)
		elif raw_amount is float and is_finite(raw_amount) and raw_amount >= 0.0 and is_equal_approx(raw_amount, floorf(raw_amount)):
			amount = int(raw_amount)
		var maximum := MAX_STACK_SIZE if bool(ITEM_DEFINITIONS[item_id].get("stackable", true)) else 1
		restored[item_id] = mini(amount, maximum)
	counts = restored
