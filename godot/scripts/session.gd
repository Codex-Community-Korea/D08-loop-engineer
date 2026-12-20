extends Node

const Catalog := preload("res://scripts/collection_catalog.gd")
const SAVE_PATH := "user://tarot_letter_day.json"
const START_ENERGY := 3
const MAX_ENERGY := 6
const LAST_AGE := 31
const ORACLE_AGES := [1,11,21,31]
const TOPICS := {
	"growth":"무엇을 배워 어떤 일을 하게 될까?",
	"bonds":"누가 내 곁에 남을까?",
	"wealth":"무엇을 잃고 무엇이 남을까?",
	"change":"나는 어디에서 살게 될까?"
}
const DOOR_EVENT := "21세 10월 14일. 철거 첫날, 골목 끝 단칸방의 푸른 문이 마지막으로 닫혔다."
const LATER_EVENT := "31세 11월 8일. 철거 현장에서 거둔 푸른 문고리가 동네 기록관의 전시함에 들어갔다."
const CLUES := {
	"growth":["닳은 손잡이 곁에 일하다 굳은 손이 스친다.", "문턱 가까이 놓인 마지막 상자에 오래 쓴 연장이 보인다.", "한 사람이 낡은 손잡이를 돌린다. 발치에 상자가 있다.", "누군가 낡은 금속을 닦고 작은 글씨로 그 사연을 적는다."],
	"bonds":["누군가 떠난 자리에도 손때 묻은 물건이 남는다.", "문이 닫히기 전 두 손이 마지막 상자를 받친다.", "한 손이 마지막 상자를 받쳐 준다. 얼굴은 보이지 않는다.", "낯선 손들이 유리 너머 같은 물건 앞에 멈춘다."],
	"wealth":["불이 꺼진 뒤에도 푸른 칠은 한동안 남는다.", "마지막 상자에는 모두 담을 수 없는 것들이 있다.", "주머니에 있던 열쇠로는 다시 들어갈 수 없다.", "버려졌다고 여긴 금속 조각이 유리 아래 남는다."],
	"change":["불이 꺼진 뒤에도 푸른 칠은 한동안 남는다.", "언젠가 익숙한 문턱에 마지막 상자를 내려놓는다.", "상자가 문턱을 넘고 나면 푸른 문은 다시 열리지 않는다.", "오래된 문의 한 조각이 낯선 유리 아래 놓인다."]
}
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
var repair_practice := false
var shared_order := false
var deposit := 0
var workshop_ready := false
var door_seen := false
var later_event_seen := false
var comparison: Dictionary = {}
var catalog_counts: Dictionary = {}
var catalog_marks: Dictionary = {}
var catalog_cards: Dictionary = {}
var catalog_places: Dictionary = {}
var display_relic := -1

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
	repair_practice = false
	shared_order = false
	deposit = 0
	workshop_ready = false
	door_seen = false
	later_event_seen = false
	comparison.clear()
	catalog_marks.clear()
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
	if not resolved or age >= LAST_AGE or (age == 21 and not door_seen):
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
	if location not in ["school","gym","room","gear","avatar","journal"]:
		return
	place = location
	if location == "journal":
		_catalog_once("journal",str(age))
	save_state()

func choose(action: String) -> bool:
	var cost := 1 if action == "letter" else 2
	if age != 17 or place != "school" or resolved or choice != "" or action not in ["letter","promise"] or energy < cost:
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
	_catalog_once("train",str(age))
	energy -= 2
	save_state()
	return true

func prepare(action: String) -> bool:
	if age != 18 or place != "school" or resolved or energy < 2:
		return false
	match action:
		"repair":
			if repair_practice:
				return false
			repair_practice = true
			deposit = 20
		"order":
			if shared_order:
				return false
			shared_order = true
		_:
			return false
	energy -= 2
	save_state()
	return true

func finish_preparation() -> bool:
	if age != 20 or place != "room" or resolved or energy < 2 or route == "" or (route == "jiyun" and not shared_order):
		return false
	energy -= 2
	if route == "owner":
		deposit += 40
	elif route == "jiyun":
		workshop_ready = true
	return reveal()

func door_outcome() -> Dictionary:
	if route == "owner" and deposit >= 60:
		return {"place":"내 이름으로 계약한 새 방", "companion":"가게 주인",
			"text":"가게 주인이 손수레를 끌고 왔다. 수습 때부터 모은 60만 원을 보증금으로 내고, 내 이름으로 받은 새 방 열쇠를 돌렸다."}
	if route == "jiyun" and workshop_ready:
		return {"place":"지윤과 꾸린 작업실의 딸린 방", "companion":"지윤",
			"text":"지윤과 첫 의뢰를 마쳤다. 다음 일감도 함께 맡기로 하고 작업실에 딸린 방을 얻었다. 둘이 마지막 상자를 작업대 아래에 내려놓았다."}
	if route == "jiyun":
		return {"place":"이모의 집", "companion":"지윤",
			"text":"지윤이 마지막 상자를 함께 들었다. 작업 공간을 구하는 동안 이모 집에 잠시 짐을 풀었다."}
	return {"place":"이모의 집", "companion":"이모",
		"text":"이모가 수레를 빌려 왔다. 모아 둔 돈으로 보증금을 내기엔 모자라 이모 집에 잠시 짐을 풀었다."}

func witness_door() -> bool:
	if age != 21 or not resolved or door_seen:
		return false
	door_seen = true
	save_state()
	return true

func witness_later_event() -> bool:
	if age != LAST_AGE or not resolved or later_event_seen:
		return false
	later_event_seen = true
	save_state()
	return true

func replay_key_choice() -> bool:
	if age != 21 or not door_seen or comparison.is_empty():
		return false
	var seen_endings := endings.duplicate()
	_restore_state(comparison.duplicate(true))
	endings.assign(seen_endings)
	save_state()
	return true

func offer_key(recipient: String) -> bool:
	if place != "room" or age != 19 or resolved or route != "" or recipient not in ["jiyun","owner"]:
		return false
	if comparison.is_empty():
		comparison = _snapshot().duplicate(true)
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
	var milestone := ORACLE_AGES.find(age)
	return str(CLUES[topic][milestone])

func reveal_oracle() -> bool:
	if age not in ORACLE_AGES or place != "room" or topic == "" or resolved:
		return false
	note = continuity_text()
	note_source = "신탁"
	resolved = true
	var names: Array = hand.map(func(card: int) -> String: return ARCANA[card])
	history.append({"age":age,"topic":topic,"cards":names,"note":note,"source":note_source})
	save_state()
	return true

func swap_cards(from: int, to: int) -> bool:
	if not can_swap() or from == to or from not in [0,1,2] or to not in [0,1,2]:
		return false
	var first := hand[from]
	hand[from] = hand[to]
	hand[to] = first
	swapped = true
	_catalog_once("swap",str(age))
	save_state()
	return true

func chance() -> float:
	var base := 0.68 if choice == "letter" else 0.6
	if hand.size() == 3:
		var need := (hand[2] + int(hand[2] / 3.0)) % 3
		base += 0.04 if hand[0] % 3 == need else -0.04
	return clampf(base,0.1,0.94)

func reveal() -> bool:
	if age not in [17,18,19,20] or place != "room" or resolved or (age == 17 and choice == "") or (age == 19 and route == ""):
		return false
	success = roll < chance() if age == 17 else true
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

func _snapshot() -> Dictionary:
	return {
		"place":place,"choice":choice,"energy":energy,"roll":roll,"age":age,"capacity":capacity,
		"trained":trained,"resolved":resolved,"success":success,"route":route,
		"hand":hand,"swapped":swapped,"coat_unlocked":coat_unlocked,"coat_worn":coat_worn,
		"history":history,"endings":endings,"inventory":inventory.to_json(),
		"note":note,"note_source":note_source,"topic":topic,"life_id":life_id,
		"repair_practice":repair_practice,"shared_order":shared_order,"deposit":deposit,
		"workshop_ready":workshop_ready,"door_seen":door_seen,"later_event_seen":later_event_seen
	}

func _catalog_once(metric: String, milestone: String) -> void:
	var token := metric + ":" + milestone
	if catalog_marks.has(token):
		return
	catalog_marks[token] = true
	catalog_counts[metric] = int(catalog_counts.get(metric,0)) + 1

func _track_collection() -> void:
	catalog_counts["age"] = maxi(int(catalog_counts.get("age",0)),age)
	catalog_places[place] = true
	catalog_counts["place_count"] = catalog_places.size()
	var topics := {}
	var readings := 0
	for row in history:
		var year := int(row.get("age",-1))
		if row.has("topic"):
			var question := str(row.topic)
			if not catalog_marks.has("reading:" + str(year)):
				_catalog_once("reading",str(year))
				_catalog_once(question,str(year))
				for card in row.get("cards",[]):
					catalog_cards[str(card)] = true
			topics[question] = int(topics.get(question,0)) + 1
			readings += 1
		elif year >= 17 and year <= 20:
			_catalog_once("stories",str(year))
	catalog_counts["card_count"] = catalog_cards.size()
	if topics.size() == TOPICS.size():
		_catalog_once("all_topics","life")
	if readings == ORACLE_AGES.size() and topics.size() == 1:
		_catalog_once("same_topic","life")
	if repair_practice:
		_catalog_once("repair","life")
	if shared_order:
		_catalog_once("order","life")
	if later_event_seen:
		_catalog_once("exhibit","life")
	if door_seen:
		if route == "owner" and deposit >= 60:
			_catalog_once("owner_home","life")
		elif route == "jiyun" and workshop_ready:
			_catalog_once("jiyun_home","life")
		if catalog_marks.has("owner_home:life") and catalog_marks.has("jiyun_home:life"):
			_catalog_once("both_homes","life")

func select_display_relic(id: int) -> bool:
	if id < 0 or id >= Catalog.GROUPS.size()*5:
		return false
	var entry := Catalog.item(id)
	if int(catalog_counts.get(entry.metric,0)) < int(entry.target):
		return false
	display_relic = -1 if display_relic == id else id
	save_state()
	return true

func save_state() -> void:
	_track_collection()
	if _test_mode:
		return
	var file := FileAccess.open(SAVE_PATH + ".tmp",FileAccess.WRITE)
	if file == null:
		push_warning("Could not write the life save.")
		return
	var data := _snapshot()
	data["comparison"] = comparison
	data["catalog"] = {"counts":catalog_counts,"marks":catalog_marks,"cards":catalog_cards,
		"places":catalog_places,"display":display_relic}
	file.store_string(JSON.stringify(data))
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
	comparison = value.get("comparison",{})
	var catalog: Dictionary = value.get("catalog",{})
	catalog_counts = catalog.get("counts",{})
	catalog_marks = catalog.get("marks",{})
	catalog_cards = catalog.get("cards",{})
	catalog_places = catalog.get("places",{})
	display_relic = int(catalog.get("display",-1))
	_restore_state(value)
	_track_collection()

func _restore_state(data: Dictionary) -> void:
	history.clear()
	endings.clear()
	repair_practice = bool(data.get("repair_practice",false))
	shared_order = bool(data.get("shared_order",false))
	deposit = int(data.get("deposit",0))
	workshop_ready = bool(data.get("workshop_ready",false))
	door_seen = bool(data.get("door_seen",false))
	later_event_seen = bool(data.get("later_event_seen",false))
	life_id = str(data.get("life_id",life_id))
	place = str(data.get("place","school"))
	if place == "archive":
		place = "gym"
	if place not in ["school","gym","room","gear","avatar","journal"]:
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
	resolved = bool(data.get("resolved",false)) and (choice != "" or topic != "" or age in [18,19,20])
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
