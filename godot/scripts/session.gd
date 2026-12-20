extends Node

const SAVE_PATH := "user://tarot_letter_day.json"
const MAX_ENERGY := 3

var place := "school"
var choice := ""
var energy := MAX_ENERGY
var roll := 0.0
var researched := false
var resolved := false
var success := false
var inventory: PBHotbarInventory
var _test_mode := false

func _ready() -> void:
	_test_mode = OS.has_environment("TAROT_TEST")
	inventory = PBHotbarInventory.new()
	add_child(inventory)
	roll = randf()
	if not _test_mode:
		_load_state()

func new_life() -> void:
	place = "school"
	choice = ""
	energy = MAX_ENERGY
	roll = randf()
	researched = false
	resolved = false
	success = false
	inventory.remove_item("folded_letter")
	save_state()

func select_location(location: String) -> void:
	if location not in ["school", "archive", "room"]:
		return
	place = location
	save_state()

func choose(action: String) -> bool:
	var cost := 1 if action == "letter" else 2
	if place != "school" or resolved or choice != "" or action not in ["letter", "promise"] or energy < cost:
		return false
	choice = action
	energy -= cost
	if action == "letter":
		inventory.add_item("folded_letter")
	save_state()
	return true

func look_up_contract() -> bool:
	if place != "archive" or researched or resolved or energy < 1:
		return false
	researched = true
	energy -= 1
	save_state()
	return true

func chance() -> float:
	var base := 0.68 if choice == "letter" else 0.6
	if researched:
		base += 0.16
		if inventory.get_quantity("folded_letter") > 0:
			base += 0.06
	return base

func reveal() -> bool:
	if place != "room" or choice == "" or resolved:
		return false
	success = roll < chance()
	resolved = true
	save_state()
	return true

func save_state() -> void:
	if _test_mode:
		return
	var file := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		push_warning("Could not write the school save.")
		return
	file.store_string(JSON.stringify({
		"place":place, "choice":choice, "energy":energy, "roll":roll,
		"researched":researched, "resolved":resolved, "success":success,
		"inventory":inventory.to_json()
	}))
	file.close()
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(SAVE_PATH + ".tmp"),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if error != OK:
		push_warning("Could not replace the school save.")

func _load_state() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not value is Dictionary:
		return
	var data: Dictionary = value
	place = str(data.get("place","school"))
	if place not in ["school","archive","room"]:
		place = "school"
	choice = str(data.get("choice",""))
	if choice not in ["","letter","promise"]:
		choice = ""
	energy = clampi(int(data.get("energy",MAX_ENERGY)),0,MAX_ENERGY)
	roll = clampf(float(data.get("roll",roll)),0.0,1.0)
	researched = bool(data.get("researched",false))
	resolved = bool(data.get("resolved",false)) and choice != ""
	success = bool(data.get("success",false)) and resolved
	var inventory_data: String = str(data.get("inventory",""))
	if not inventory_data.is_empty():
		inventory.from_json(inventory_data)
