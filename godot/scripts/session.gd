extends Node

const SAVE_PATH := "user://tarot_letter_day.json"
const START_ENERGY := 3
const MAX_ENERGY := 6
const LAST_AGE := 31
const ORACLE_AGES := [1,11,21,31]
const TOPICS := {"growth":"성장운","bonds":"인연운","wealth":"재물운","change":"전환운"}
const ARCANA := [
	"바보","마법사","여사제","여황제","황제","교황","연인","전차",
	"힘","은둔자","운명","정의","매달린 이","죽음","절제","악마",
	"탑","별","달","태양","심판","세계","문","실"
]

var place := "school"
var choice := ""
var age := 0
var capacity := START_ENERGY
var energy := START_ENERGY
var roll := 0.0
var trained := false
var resolved := false
var success := false
var route := ""
var hand: Array[int] = []
var swapped := false
var coat_unlocked := false
var coat_worn := false
var note := ""
var note_source := ""
var topic := ""
var life_id := ""
var endings: Array[String] = []
var history: Array[Dictionary] = []
var open_friend_on_arrival := false
var awaiting_resume_choice := false
var inventory: PBHotbarInventory
var _test_mode := false

func _ready() -> void:
	_test_mode = OS.has_environment("TAROT_TEST")
	inventory = PBHotbarInventory.new()
	add_child(inventory)
	_reset_year()
	life_id = str(randi()) + ":" + str(Time.get_ticks_usec())
	if not _test_mode:
		_load_state()
		awaiting_resume_choice = age > 0

func _reset_year() -> void:
	place = "school"
	choice = ""
	energy = capacity
	roll = randf()
	trained = false
	resolved = false
	success = false
	swapped = false
	note = ""
	note_source = ""
	topic = ""
	inventory.remove_item("folded_letter")
	hand.clear()
	while hand.size() < 3:
		var card := randi_range(0, ARCANA.size()-1)
		if card not in hand:
			hand.append(card)

func new_life() -> void:
	awaiting_resume_choice = false
	life_id = str(randi()) + ":" + str(Time.get_ticks_usec())
	age = 0
	capacity = START_ENERGY
	route = ""
	open_friend_on_arrival = false
	history.clear()
	_reset_year()
	save_state()

func start_over() -> bool:
	if not _test_mode and FileAccess.file_exists(SAVE_PATH):
		var save := ProjectSettings.globalize_path(SAVE_PATH)
		if DirAccess.copy_absolute(save,save + ".previous") != OK:
			return false
	new_life()
	return true

func advance_year() -> bool:
	if not resolved or age >= LAST_AGE:
		return false
	if trained:
		capacity = mini(MAX_ENERGY, capacity+1)
	age += 1
	_reset_year()
	save_state()
	return true

func finish_prologue() -> bool:
	if age in ORACLE_AGES or age in [17,18,19,20] or resolved:
		return false
	resolved = true
	success = true
	history.append({"age":age,"choice":"","success":true})
	return advance_year()

func select_location(location: String) -> void:
	if location not in ["school","gym","room","gear","avatar"]:
		return
	place = location
	save_state()

func choose(action: String) -> bool:
	var cost := 1 if action == "letter" else 2
	if place != "school" or resolved or choice != "" or action not in ["letter","promise"] or energy < cost:
		return false
	choice = action
	energy -= cost
	if action == "letter":
		inventory.add_item("folded_letter")
	save_state()
	return true

func train() -> bool:
	if place != "gym" or trained or resolved or age >= 20 or capacity >= MAX_ENERGY or energy < 2:
		return false
	trained = true
	energy -= 2
	save_state()
	return true

func offer_key(recipient: String) -> bool:
	if place != "room" or age != 19 or resolved or choice == "" or route != "" or recipient not in ["jiyun","owner"]:
		return false
	route = recipient
	save_state()
	return true

func can_equip() -> bool:
	return age == 17 and energy == capacity and not resolved and choice == "" and not trained

func toggle_coat() -> bool:
	if not coat_unlocked or not can_equip():
		return false
	coat_worn = not coat_worn
	save_state()
	return true

func can_swap() -> bool:
	return coat_worn and not swapped and not resolved and age in ORACLE_AGES and topic != ""

func prior_reading() -> Dictionary:
	for index in range(history.size()-1,-1,-1):
		var row := history[index]
		if row.get("topic","") == topic and int(row.get("age",0)) < age:
			return row
	return {}

func select_topic(id: String) -> bool:
	if age not in ORACLE_AGES or topic != "" or not TOPICS.has(id) or resolved:
		return false
	topic = id
	var previous: Array = prior_reading().get("cards",[])
	if not previous.is_empty():
		var next: Array[int] = []
		for original in hand:
			var card := original
			while ARCANA[card] in previous or card in next:
				card = (card+1)%ARCANA.size()
			next.append(card)
		hand = next
	save_state()
	return true

func continuity_text() -> String:
	var previous := prior_reading()
	var anchor := ""
	match topic:
		"growth": anchor = "지금 배우는 습관이 나중의 선택에 남는다."
		"bonds": anchor = "가까운 인연은 한 번의 만남보다 그 뒤에 지킨 약속에서 자란다."
		"wealth": anchor = "손에 쥔 자원을 어디에 쓰는지가 다음 기회를 바꾼다."
		_: anchor = "달라지는 상황을 피하기보다 그 속에서 지킬 것을 고른다."
	if not previous.is_empty():
		return "%s세에 읽은 주제를 이번에는 %s 카드에서 다시 살핀다. %s" % [int(previous.age),ARCANA[hand[0]],anchor]
	return anchor

func reveal_oracle() -> bool:
	if age not in ORACLE_AGES or place != "room" or topic == "" or resolved:
		return false
	note = continuity_text()
	note_source = "기본 해설"
	resolved = true
	success = roll < chance()
	var names: Array = hand.map(func(card: int) -> String: return ARCANA[card])
	history.append({"age":age,"topic":topic,"cards":names,"note":note,"source":note_source,"success":success})
	if not success:
		coat_unlocked = true
	save_state()
	return true

func record_note(year: int, text: String, source: String) -> void:
	for row in history:
		if int(row.get("age",0)) == year and row.has("topic"):
			row["note"] = text
			row["source"] = source
			if year == age:
				note = text
				note_source = source
			save_state()
			return

func swap_cards(from: int, to: int) -> bool:
	if not can_swap() or from == to or from not in [0,1,2] or to not in [0,1,2]:
		return false
	var first := hand[from]
	hand[from] = hand[to]
	hand[to] = first
	swapped = true
	save_state()
	return true

func chance() -> float:
	var base := 0.68 if choice == "letter" else 0.6
	if hand.size() == 3:
		var need := (hand[2] + int(hand[2] / 3.0)) % 3
		base += 0.04 if hand[0] % 3 == need else -0.04
	return clampf(base,0.1,0.94)

func reveal() -> bool:
	if age not in [17,18,19,20] or place != "room" or choice == "" or resolved or (age == 19 and route == ""):
		return false
	success = roll < chance()
	resolved = true
	history.append({"age":age,"choice":choice,"success":success})
	if not success or age == 20:
		coat_unlocked = true
	if age == 20 and route != "" and route not in endings:
		endings.append(route)
	save_state()
	return true

func trait_total(tag: String) -> int:
	var count := 0
	for record in history:
		if record.get("choice","") == tag:
			count += 1
	if not resolved and choice == tag:
		count += 1
	return count

func save_state() -> void:
	if _test_mode:
		return
	var file := FileAccess.open(SAVE_PATH + ".tmp",FileAccess.WRITE)
	if file == null:
		push_warning("Could not write the life save.")
		return
	file.store_string(JSON.stringify({
		"place":place,"choice":choice,"energy":energy,"roll":roll,"age":age,"capacity":capacity,
		"trained":trained,"resolved":resolved,"success":success,"route":route,
		"hand":hand,"swapped":swapped,"coat_unlocked":coat_unlocked,"coat_worn":coat_worn,
		"history":history,"endings":endings,"inventory":inventory.to_json(),
		"note":note,"note_source":note_source,"topic":topic,"life_id":life_id
	}))
	file.close()
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(SAVE_PATH + ".tmp"),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if error != OK:
		push_warning("Could not replace the life save.")

func _load_state() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not value is Dictionary:
		return
	var data: Dictionary = value
	life_id = str(data.get("life_id",life_id))
	place = str(data.get("place","school"))
	if place == "archive":
		place = "gym"
	if place not in ["school","gym","room","gear","avatar"]:
		place = "school"
	choice = str(data.get("choice",""))
	if choice not in ["","letter","promise"]:
		choice = ""
	age = int(data.get("age",17))
	if age < 0 or age > LAST_AGE:
		age = 17
	capacity = clampi(int(data.get("capacity",START_ENERGY)),START_ENERGY,MAX_ENERGY)
	energy = clampi(int(data.get("energy",capacity)),0,capacity)
	roll = clampf(float(data.get("roll",roll)),0,1)
	trained = bool(data.get("trained",false))
	topic = str(data.get("topic",""))
	if not TOPICS.has(topic):
		topic = ""
	resolved = bool(data.get("resolved",false)) and (choice != "" or topic != "")
	if not resolved and bool(data.get("researched",false)):
		energy = mini(energy + 1,capacity)
	success = bool(data.get("success",false)) and resolved
	route = str(data.get("route",""))
	if route not in ["","jiyun","owner"]:
		route = ""
	swapped = bool(data.get("swapped",false))
	coat_unlocked = bool(data.get("coat_unlocked",resolved and not success))
	coat_worn = bool(data.get("coat_worn",false)) and coat_unlocked
	note = str(data.get("note",""))
	note_source = str(data.get("note_source",""))
	var saved_cards: Variant = data.get("hand",[])
	var checked: Array[int] = []
	if saved_cards is Array:
		for item in saved_cards:
			if (item is float or item is int) and int(item) in range(ARCANA.size()) and int(item) not in checked:
				checked.append(int(item))
	if checked.size() == 3:
		hand = checked
	for row: Variant in data.get("history",[]):
		if row is Dictionary:
			history.append(row)
	if history.is_empty() and resolved:
		history.append({"age":age,"choice":choice,"success":success})
	for recipient: Variant in data.get("endings",[]):
		if recipient in ["jiyun","owner"] and not endings.has(str(recipient)):
			endings.append(str(recipient))
	var inventory_data := str(data.get("inventory",""))
	if not inventory_data.is_empty():
		inventory.from_json(inventory_data)
