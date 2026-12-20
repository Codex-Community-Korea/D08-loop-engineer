extends Node
class_name PBHotbarInventory
## Lightweight 8-Slot Cozy RPG Hotbar Inventory with JSON Save/Load

signal inventory_changed(slots: Array)
signal slot_selected(index: int)

@export var slot_count: int = 8
var selected_index: int = 0
var slots: Array = []

func _ready() -> void:
	_ensure_slots()

func _ensure_slots() -> void:
	if slots.size() == slot_count:
		return
	slots.clear()
	for _i in range(slot_count):
		slots.append({"item_id": "", "qty": 0})

func add_item(item_id: String, qty: int = 1) -> bool:
	_ensure_slots()
	if item_id == "" or qty <= 0:
		return false
	for s in slots:
		if s["item_id"] == item_id:
			s["qty"] += qty
			emit_signal("inventory_changed", slots)
			return true
	for s in slots:
		if s["item_id"] == "":
			s["item_id"] = item_id
			s["qty"] = qty
			emit_signal("inventory_changed", slots)
			return true
	return false

func remove_item(item_id: String, qty: int = 1) -> bool:
	for s in slots:
		if s["item_id"] == item_id and s["qty"] >= qty:
			s["qty"] -= qty
			if s["qty"] <= 0:
				s["item_id"] = ""
				s["qty"] = 0
			emit_signal("inventory_changed", slots)
			return true
	return false

func get_quantity(item_id: String) -> int:
	var total := 0
	for s in slots:
		if s["item_id"] == item_id:
			total += int(s["qty"])
	return total

func select_slot(index: int) -> void:
	selected_index = clampi(index, 0, max(0, slots.size() - 1))
	emit_signal("slot_selected", selected_index)

func to_json() -> String:
	return JSON.stringify({"selected": selected_index, "slots": slots})

func from_json(raw: String) -> void:
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) == TYPE_DICTIONARY and parsed.has("slots"):
		selected_index = int(parsed.get("selected", 0))
		slots = parsed["slots"]
		emit_signal("inventory_changed", slots)
