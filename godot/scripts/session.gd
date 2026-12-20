extends Node

const RankNames := preload("res://scripts/rank_sample_names.gd")
const Catalog := preload("res://scripts/collection_catalog.gd")
const SchoolPaths := preload("res://scripts/school_paths.gd")
const CAREER_NAMES := {"jiyun":"대학 진학","owner":"회사 취업","founder":"창업 준비"}
const CONTRACT_COST := 30000
const CONTRACT_REVENUE := 80000
const CONTRACT_NETWORK := 4
const SAVE_PATH := "user://tarot_letter_day.json"
const SLOT_PREFS := "user://tarot_save_slots.cfg"
const SAVE_SLOTS := 10
const RANK_SAMPLE_COUNT := 1085
const BIRTH_YEAR := 1990
const START_ENERGY := 3
const MAX_ENERGY := 6
const TRAINING_FOR_CAPACITY := 3
const MAX_WORKOUTS_PER_YEAR := 2
const MAX_STRESS := 100
const STRESS_ENERGY_THRESHOLD := 65
const INVESTMENT_BASE_CHANCE := 0.42
const INVESTMENT_MAX_CHANCE := 0.68
const INVESTMENT_STUDY_BONUS := 0.03
const INVESTMENT_STUDY_CAP := ceili((INVESTMENT_MAX_CHANCE-INVESTMENT_BASE_CHANCE)/INVESTMENT_STUDY_BONUS)
const REEMPLOYMENT_NETWORK_GOAL := 5
const NETWORK_STYLE_BONUS_CAP := 2
const ANNUAL := {
	"study":{"name":"공부하기","place":"school","age":5,"cost":1},
	"friend":{"name":"친구에게 연락하기","place":"school","age":5,"cost":1},
	"work":{"name":"일 경험 쌓기","place":"school","age":15,"cost":2},
	"network":{"name":"동네 모임에 가기","place":"journal","age":15,"cost":1},
	"home":{"name":"집안일 돕기","place":"room","age":5,"cost":1},
	"rest":{"name":"쉬는 날 갖기","place":"room","age":5,"cost":0},
	"leisure":{"name":"취미에 시간 쓰기","place":"room","age":10,"cost":1},
	"style":{"name":"옷과 신발 장만하기","place":"room","age":13,"cost":1},
	"trip":{"name":"가까운 곳으로 여행하기","place":"room","age":18,"cost":1},
	"service":{"name":"지역 활동 참여","place":"journal","age":20,"cost":1}
}
const ACTIVITY_EXPENSE := {"leisure":12000,"style":40000,"trip":80000}
const ACTIVITY_STRESS := {"study":5,"work":18,"friend":-6,"network":3,"home":-3,
	"rest":-20,"leisure":-14,"style":-6,"trip":-24,"service":4}
const YEAR_GOALS := {"study":"공부 1회","train":"운동 2회","friend":"친구에게 연락 1회",
	"work":"올해 근무 1회","reserve":"올해 손익 +10만 원"}
const HOMES := {
	"": {"name":"가족 집","deposit":0,"rent":0},
	"studio": {"name":"원룸","deposit":500000,"rent":65000},
	"villa": {"name":"빌라","deposit":2400000,"rent":120000},
	"apartment": {"name":"아파트","deposit":8000000,"rent":240000},
	"support": {"name":"공공 임대방","deposit":0,"rent":30000},
}
const PUBLIC_ROLES := ["참여 기록 없음","지방의회 의원","국회의원","대통령"]
const PUBLIC_AGE := [25,32,40]
const PUBLIC_SERVICE := [6,10,16]
const BUSINESS_LEVELS := ["사업 준비","가게 운영","두 번째 점포","중견 기업","기업집단"]
const BUSINESS_COST := [12000000,15000000,35000000,75000000]
const BUSINESS_WINS := [0,3,7,12]
const RANK_TITLES := {
	"age":"나이","wealth":"순자산","friend":"인연","items":"아이템","training":"체력","study":"지능",
	"public":"공직","business":"사업"
}
const SEASON_METRICS := ["age","wealth","friend","items"]
const LAST_AGE := 85
const MENTOR_AGE := 31
# The wage on 1 January. 2005 changed again that September.
const HOURLY_WAGE := {
	2005:2840,2006:3100,2007:3480,2008:3770,2009:4000,2010:4110,
	2011:4320,2012:4580,2013:4860,2014:5210,2015:5580,2016:6030,2017:6470,
	2018:7530,2019:8350,2020:8590,2021:8720,2022:9160,2023:9620,2024:9860,
	2025:10030,2026:10320
}
const INVEST_FRACTIONS := [20,50,80]
# Design weights for the simulation, separate from the official wage table.
const FAMILY_WEIGHTS := [["budgeted",25],["steady",60],["comfortable",15]]
const LIFESPAN_BANDS := [[24,44,7],[45,64,13],[65,79,30],[80,LAST_AGE,50]]
const ORACLE_AGES := [11,21,31,41,51,61,71,81]
const STORY_YEARS := [2,5,8,10,11,15,17,18,19,20,21,31,32,41,42,51,52,61,62,71,72,81,82,85]
const STORY_CAPTIONS := {
	2:"돌봄을 고르는 날",5:"돌봄이 남긴 것",8:"외환위기 이후",10:"2000년의 동네",11:"두 번째 신탁",
	15:"같은 토요일의 두 제안",17:"첫 진로 상담",18:"실습과 진학 준비",19:"대학과 취업",20:"첫 연락",21:"가족이 이사하는 날",
	31:"도서관의 가을",32:"도서관에서 돌아온 뒤",41:"새 거처의 신탁",42:"이주 제안",51:"일의 신탁",52:"현장훈련",
	61:"도서관의 신탁",62:"주민 수업 첫날",71:"돌봄의 신탁",72:"동네 돌봄 모임",81:"생활의 신탁",82:"이웃의 제안",85:"생애의 마지막 해",
}
const LATER_DECADES := {
	41: ["오래 살던 동네에서 거처를 다시 고를 수 있다. 한 번 놓치면 다음 모집까지 기다려야 한다.","5월 23일, 정비 구역에 사는 주민에게 이주용 임대주택을 신청할 차례가 왔다.","이주용 임대주택 신청 · 보증금 없이 입주"],
	51: ["익숙한 일이 줄어들 때 예전에 익힌 기술로 다시 일할 문이 열린다.","9월 12일, 거래처였던 수리업체가 중장년 현장훈련 자리를 소개해 왔다.","현장훈련 수료 · 정규 근무 자격"],
	61: ["나중에 배운 것을 사람들에게 직접 써 먹고, 활동비를 받을 기회가 온다.","4월 17일, 도서관이 주민 디지털 수업을 맡아 줄 사람을 모집했다.","주민 수업 맡기 · 활동비 30만 원"],
	71: ["혼자 하던 일을 이웃과 나누면 다음 해 생활에 여유가 생긴다.","6월 10일, 이웃들이 장보기와 병원 동행을 번갈아 맡는 모임을 꾸렸다.","동네 돌봄 모임 참여 · 인연 증가와 스트레스 완화"],
	81: ["안부를 주고받아 온 사람의 제안이 생활의 부담을 덜어 줄 것이다.","10월 6일, 이웃이 주민센터의 식사와 이동 지원을 함께 신청하자고 제안했다.","식사·이동 지원 신청 · 생활비 20만 원"],
}
const TOPICS := {
	"growth":"인생운",
	"bonds":"인연운",
	"wealth":"재물운",
	"change":"변화운"
}
const DOOR_EVENT := "2011년 10월 14일. 오래 살던 아파트의 계약이 끝나 부모님이 이사했다."
const LATER_EVENT := "2021년 11월 8일. 동네 도서관에서 후배들과 진로 경험을 나누는 자리에 처음 참여했다."
const CLUES := {
	"growth":["집 바깥에서 배운 일이 훗날 첫 일자리나 입학의 발판이 된다.", "바라보던 자리가 줄어든다. 미리 공부해 두면 남은 자리 중에서 고를 수 있다.", "이미 익힌 일을 어디에서 이어 갈지 결정할 때가 온다.", "네가 거쳐 온 진로를 다른 사람에게 설명할 기회가 온다."],
	"bonds":["같은 식탁에 앉은 사람과 함께 낯선 곳에서 생활하게 된다.", "연락을 이어 온 사람 하나가 네 발로 서는 데 필요한 정보를 건넨다.", "곁에 설 사람이 지금까지 쌓은 관계에 따라 달라진다.", "먼저 걸어 본 길을 누군가에게 알려 줄 자리가 생긴다."],
	"wealth":["집안의 지출이 달라질 때, 따로 남겨 둔 돈이 선택지를 만든다.", "적은 돈이라도 직접 벌어 남겨 두면 나중에 모자란 생활비를 채울 수 있다.", "그동안 남겨 둔 돈을 지금 써서 첫 생활의 부담을 줄일 수 있다.", "돈 대신 네 경험을 나누는 일이 새로운 사람을 데려온다."],
	"change":["같이 사는 사람은 그대로인데 창밖 풍경이 달라진다.", "익숙한 문턱에 마지막 상자를 내려놓을 때가 온다. 그 전에 또 다른 거처를 알아볼 수 있다.", "익숙한 곳을 떠나는 날, 준비한 사람에게는 갈 곳이 하나 더 있다.", "오래전에 자주 가던 곳에서 새로운 역할을 맡을 기회가 생긴다."]
}
const EARLY_FORECAST := {
	"growth":{"at":18,"window":"18세 · 첫 진로 기회","action":"신탁 이후 공부 2회","effect":"18세에는 진로 준비에 행동력이 덜 든다.","counter":"study","goal":2},
	"bonds":{"at":20,"window":"20세 · 인연을 통한 기회","action":"신탁 이후 친구에게 연락 2회","effect":"때가 되면 부족한 지원 준비를 도와줄 사람이 생긴다.","counter":"friend","goal":2},
	"wealth":{"at":21,"window":"21세 · 독립 자금 기회","action":"신탁 이후 근무 1회, 현금 20만 원 마련","effect":"독립할 때 생활비가 모자라면 모아 둔 현금으로 부족분을 채울 수 있다.","counter":"work","goal":1},
	"change":{"at":21,"window":"21세 · 거처를 고를 기회","action":"신탁 이후 집안일 돕기 2회","effect":"기존 계획에 더해 거처를 하나 더 고를 수 있다.","counter":"home","goal":2},
}
const CHILDHOOD_SUPPORT := {
	"family":{"choice":"부모님이 번갈아 돌보기","result":"5세 · 가족 지원금 6만 원","event":"부모님이 서로 근무 시간을 맞추며 아이를 돌봤다."},
	"growth":{"choice":"그림책을 읽어 주는 돌봄 모임에 가기","result":"5세 · 지능 +2","event":"함께 그림책을 읽은 경험 덕분에 이야기를 빨리 따라갈 수 있게 됐다."},
	"bonds":{"choice":"같은 골목 이웃과 번갈아 돌보기","result":"5세 · 인연 +4","event":"돌봄을 나눴던 가족들과 학교 앞에서도 자주 만났다."},
	"wealth":{"choice":"외가에 맡기고 보육비 모으기","result":"5세 · 가족 저축 18만 원","event":"외가에서 돌보는 동안 남겨 둔 보육비를 가족이 첫 저축으로 건넸다."},
	"change":{"choice":"동네 놀이모임에 보내기","result":"5세 · 체력과 운동 누적 +2","event":"또래와 공터에서 뛰어논 시간이 운동을 시작할 밑바탕이 됐다."},
}
const ARCANA := [
	"바보","마법사","여사제","여황제","황제","교황","연인","전차",
	"힘","은둔자","운명","정의","매달린 이","죽음","절제","악마",
	"탑","별","달","태양","심판","세계"
]
const PREPARATION_GUIDES := {
	"growth":[1,5,7,9,19],
	"bonds":[3,6,8,14,17],
	"wealth":[4,11,14,21],
	"change":[0,7,10,13,16],
}
const BIRTH_DORM_SUPPORT := {
	50000:[0,1,2,5,8,9,12,18],
	100000:[3,6,7,11,13,14,15,16],
	150000:[4,10,17,19,20,21],
}
const BIRTH_SUPPORT_ENTRY := "첫 신탁 · 기숙사 지원"
const FATE_CHECKPOINT := {
	"growth":"진로 체험 수업에 가기",
	"bonds":"지윤과 진로 자료를 같이 찾아보기",
	"wealth":"가게에서 판매 장부를 배워 보기",
	"change":"부모님과 동네 주거 상담에 가기",
}

var place := "school"
var choice := ""
var age := 0
var capacity := START_ENERGY
var energy := START_ENERGY
var roll := 0.0
var trained := false
var workouts_year := 0
var training_progress := 0
var training_total := 0
var annual_done: Array[String] = []
var annual_counts: Dictionary = {}
var cash := 0
var stress := 0
var network_points := 0
var presentation := 0
var savings := 0
var debt := 0
var housing := ""
var fate_preparation: Dictionary = {}
var career_credential := false
var childhood_support := ""
var year_goal := ""
var goals_met := 0
var previous_year_summary := ""
var recent_conversations: Array[Dictionary] = []
var _rank_samples: Array[Dictionary] = []
var _rank_sample_season := ""
var ledger: Array[Dictionary] = []
var investment_roll := 0.0
var annual_gross := 0
var public_roll := 0.0
var business_roll := 0.0
var public_role := 0
var last_election_age := -1
var business_level := 0
var profitable_years := 0
var career_result := ""
var fate_seed := 0
var family_profile := "steady"
var fate_end_age := LAST_AGE
var life_ended := false
var resolved := false
var success := false
var route := ""
var hand: Array[int] = []
var oracle_fan: Array[int] = []
var oracle_picks: Array[int] = []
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
var open_settings_on_arrival := false
var open_rank_on_arrival := false
var neighborhood_panel := ""
var awaiting_resume_choice := false
var birth_oracle := true
var judge_demo := "--judge-demo" in OS.get_cmdline_user_args()
var judge_previous_home := ""
var _judge_care_checkpoint: Dictionary = {}
var inventory: PBHotbarInventory
var _test_mode := false
var _test_saves: Dictionary = {}
var _empty_inventory := ""
var active_slot := 0
var repair_practice := false
var shared_order := false
var deposit := 0
var workshop_ready := false
var door_seen := false
var later_event_seen := false
var catalog_counts: Dictionary = {}
var catalog_marks: Dictionary = {}
var catalog_cards: Dictionary = {}
var catalog_places: Dictionary = {}
var equipped_relics: Dictionary = {}
var crisis_habit := ""

func _ready() -> void:
	_test_mode = OS.has_environment("TAROT_TEST") or judge_demo
	inventory = PBHotbarInventory.new()
	add_child(inventory)
	_empty_inventory = inventory.to_json()
	_assign_birth()
	_reset_year()
	if not _test_mode:
		var preferences := ConfigFile.new()
		if preferences.load(SLOT_PREFS) == OK:
			active_slot = clampi(int(preferences.get_value("saves","active",0)),0,SAVE_SLOTS-1)
		var saved := _read_slot(active_slot)
		if not saved.is_empty():
			_load_state(saved)
			awaiting_resume_choice = age > 0
		elif not FileAccess.file_exists(_slot_path(active_slot)):
			save_state()

func _reset_year() -> void:
	place = "tarot" if age == 0 and birth_oracle else "school"
	if age == 42:
		place = "room"
	choice = ""
	energy = capacity - int(stress >= STRESS_ENERGY_THRESHOLD)
	year_goal = ""
	var year_random := RandomNumberGenerator.new()
	year_random.seed = fate_seed + age*65537
	roll = year_random.randf()
	investment_roll = year_random.randf()
	public_roll = year_random.randf()
	business_roll = year_random.randf()
	career_result = ""
	annual_gross = 0
	trained = false
	workouts_year = 0
	annual_done.clear()
	resolved = false
	success = false
	swapped = false
	note = ""
	note_source = ""
	topic = ""
	oracle_fan.clear()
	oracle_picks.clear()
	inventory.remove_item("folded_letter")
	hand.clear()
	while hand.size() < 3:
		var card := year_random.randi_range(0, ARCANA.size()-1)
		if card not in hand:
			hand.append(card)

func _assign_birth() -> void:
	fate_seed = randi()
	life_id = str(fate_seed) + ":" + str(Time.get_ticks_usec())
	var rng := RandomNumberGenerator.new()
	rng.seed = fate_seed
	var family_pick := rng.randi_range(1,100)
	for row in FAMILY_WEIGHTS:
		family_pick -= int(row[1])
		if family_pick <= 0:
			family_profile = row[0]
			break
	var lifespan_pick := rng.randi_range(1,100)
	for row in LIFESPAN_BANDS:
		lifespan_pick -= int(row[2])
		if lifespan_pick <= 0:
			fate_end_age = rng.randi_range(row[0],row[1])
			break
	if _test_mode:
		family_profile = "steady"
		fate_end_age = LAST_AGE
	life_ended = false

func new_life() -> void:
	awaiting_resume_choice = false
	judge_previous_home = ""
	_judge_care_checkpoint.clear()
	_assign_birth()
	age = 0
	birth_oracle = true
	capacity = START_ENERGY
	training_progress = 0
	training_total = 0
	annual_counts.clear()
	cash = 0
	stress = 0
	network_points = 0
	presentation = 0
	savings = 0
	debt = 0
	housing = ""
	fate_preparation.clear()
	career_credential = false
	childhood_support = ""
	goals_met = 0
	previous_year_summary = ""
	recent_conversations.clear()
	ledger.clear()
	public_role = 0
	last_election_age = -1
	business_level = 0
	profitable_years = 0
	route = ""
	open_friend_on_arrival = false
	history.clear()
	repair_practice = false
	shared_order = false
	deposit = 0
	workshop_ready = false
	door_seen = false
	later_event_seen = false
	crisis_habit = ""
	catalog_marks.clear()
	_reset_year()
	save_state()

func start_over() -> bool:
	var path := _slot_path(active_slot)
	if not _test_mode and FileAccess.file_exists(path):
		var save := ProjectSettings.globalize_path(path)
		if DirAccess.copy_absolute(save,save + ".previous") != OK:
			return false
	new_life()
	return true

func advance_year() -> bool:
	if life_ended or not resolved or age >= LAST_AGE or (age == 21 and not door_seen):
		return false
	if age == 21:
		var door := door_outcome()
		history.append({"age":21,"chapter":"moving_day","destination":door.place,"companion":door.companion})
	_close_year_accounts()
	if training_progress >= TRAINING_FOR_CAPACITY and capacity < MAX_ENERGY:
		capacity += 1
		training_progress -= TRAINING_FOR_CAPACITY
	age += 1
	_reset_year()
	life_ended = age >= fate_end_age
	var pocket := pocket_money_for(age)
	if family_profile == "budgeted":
		pocket = roundi(pocket*0.85)
	elif family_profile == "comfortable":
		pocket = roundi(pocket*1.15)
	if pocket > 0 and not life_ended:
		_record_money("용돈",pocket)
	if age == 5:
		_apply_childhood_support()
	save_state()
	return true

func finish_prologue() -> bool:
	if is_oracle_age() or age in [17,18,19,20] or resolved:
		return false
	if age == 2 and childhood_support == "":
		return false
	if awaiting_relocation_choice():
		return false
	resolved = true
	success = true
	history.append({"age":age,"choice":"","success":true})
	return advance_year()

func next_story_age() -> int:
	for milestone in STORY_YEARS:
		if milestone > age:
			return milestone
	return -1

func can_advance_to_next_story() -> bool:
	return (age >= 3 and next_story_age() > age+1 and not life_ended and not resolved
		and not is_oracle_age() and (age not in STORY_YEARS or age == 5))

func advance_to_next_story() -> bool:
	if not can_advance_to_next_story():
		return false
	var start := age
	var destination := next_story_age()
	while age < destination and not life_ended:
		if not finish_prologue():
			break
	return age > start

func life_chapters() -> Array[Dictionary]:
	var chapters: Array[Dictionary] = []
	for entry in history:
		var at_age := int(entry.get("age",-1))
		if at_age in [0,1] and entry.has("topic"):
			chapters.append({"age":at_age,"title":"첫 신탁","detail":" · ".join(entry.get("cards",[]))})
		elif entry.has("topic"):
			chapters.append({"age":at_age,"title":"%d세 신탁" % at_age,
				"detail":str(TOPICS.get(entry.topic,"")) + " · " + " · ".join(entry.get("cards",[]))})
		elif entry.get("chapter","") == "moving_day":
			chapters.append({"age":at_age,"title":"가족이 이사하는 날","detail":"%s · %s" % [entry.destination,entry.companion]})
		elif entry.get("chapter","") == "fate_checkpoint":
			chapters.append({"age":at_age,"title":"같은 토요일의 두 제안","detail":str(entry.detail)})
		elif entry.get("chapter","") == "late_opportunity":
			chapters.append({"age":at_age,"title":str(STORY_CAPTIONS.get(at_age,"신탁에서 본 기회")),"detail":str(entry.detail)})
		elif entry.get("chapter","") == "mentor":
			chapters.append({"age":at_age,"title":"도서관 멘토링","detail":"후배들과 진로 경험을 나눴다"})
		elif entry.get("chapter","") in ["grade_choice","high_school","first_contract"]:
			chapters.append({"age":at_age,"title":str(entry.title),"detail":str(entry.detail)})
		elif entry.get("choice","") == "relocation":
			chapters.append({"age":at_age,"title":"이주 제안","detail":str(entry.after)})
	if not childhood_support.is_empty():
		chapters.append({"age":2,"title":"돌봄 선택","detail":str(CHILDHOOD_SUPPORT[childhood_support].choice)})
		if age >= 5:
			chapters.append({"age":5,"title":"돌봄이 남긴 것","detail":str(CHILDHOOD_SUPPORT[childhood_support].result).trim_prefix("5세 · ")})
	if not crisis_habit.is_empty():
		var action := "부모님과 장보기 목록을 썼다" if crisis_habit == "budget" else "동네 도서관에서 책을 빌렸다"
		chapters.append({"age":8,"title":"외환위기 이후","detail":action})
	if not route.is_empty():
		chapters.append({"age":19,"title":"첫 진로","detail":str(CAREER_NAMES[route])})
	if age == 21 and door_seen:
		chapters.append({"age":21,"title":"가족이 이사하는 날","detail":str(door_outcome().place)})
	chapters.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return int(a.age) < int(b.age))
	return chapters

func advance_from_birth() -> bool:
	return age == 0 and birth_oracle and advance_year() and finish_prologue()

func stage_judge_door() -> bool:
	if not judge_demo or age != 2 or childhood_support.is_empty():
		return false
	if _judge_care_checkpoint.is_empty():
		_judge_care_checkpoint = _read_slot(active_slot).duplicate(true)
		_judge_care_checkpoint.childhood_support = ""
	age = 21
	_reset_year()
	route = "owner"
	deposit = 40
	cash = 150000
	topic = "change"
	resolved = true
	place = "room"
	return witness_door()

func rewind_judge_care() -> bool:
	if not judge_demo or _judge_care_checkpoint.is_empty() or not door_seen:
		return false
	judge_previous_home = str(door_outcome().place)
	_load_state(_judge_care_checkpoint.duplicate(true))
	return save_state()

func stage_judge_ending() -> bool:
	if not judge_demo or age != 21 or not door_seen:
		return false
	age = 42
	fate_end_age = age
	_reset_year()
	life_ended = true
	return save_state()

func opening_card_support() -> int:
	if age != 0 or oracle_picks.is_empty():
		return 0
	if resolved:
		return birth_support_limit()
	var first_card := oracle_fan[oracle_picks[0]]
	for amount: int in BIRTH_DORM_SUPPORT:
		if first_card in BIRTH_DORM_SUPPORT[amount]:
			return amount
	return 0

func birth_dorm_reading() -> Dictionary:
	for reading in history:
		if int(reading.get("age",-1)) == 0 and reading.has("dorm_support"):
			return reading
	return {}

func birth_support_limit() -> int:
	return maxi(0,int(birth_dorm_reading().get("dorm_support",0)))

func childhood_omen() -> String:
	for row in history:
		if int(row.get("age",-1)) in [0,1] and TOPICS.has(row.get("topic","")):
			return str(row.topic)
	return ""

func choose_childhood_support(plan: String) -> bool:
	if age != 2 or resolved or childhood_support != "" or not CHILDHOOD_SUPPORT.has(plan) or (plan != "family" and plan != childhood_omen()):
		return false
	childhood_support = plan
	save_state()
	return true

func _apply_childhood_support() -> void:
	match childhood_support:
		"family": _record_money("가족 지원금",60000)
		"bonds": network_points += 4
		"wealth": _record_money("가족 저축",180000)
		"change":
			training_total += 2
			training_progress += 2

func select_location(location: String) -> void:
	if location not in ["school","gym","room","gear","avatar","journal","bank","tarot","relationships"]:
		return
	place = location
	if location == "journal":
		_catalog_once("journal",str(age))
	save_state()

func has_conversation(speaker: String, context: String) -> bool:
	for entry in recent_conversations:
		if entry.age == age and entry.speaker == speaker and entry.context == context:
			return true
	return false

func log_conversation(speaker: String, context: String, lines: Array[String]) -> void:
	if recent_conversations.size() > 0:
		var newest: Dictionary = recent_conversations.back()
		if newest.age == age and newest.speaker == speaker and newest.context == context and newest.lines == lines:
			return
	recent_conversations.append({"age":age,"speaker":speaker,"context":context,"lines":lines})
	if recent_conversations.size() > 8:
		recent_conversations.pop_front()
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

func can_train() -> bool:
	return place == "gym" and workouts_year < MAX_WORKOUTS_PER_YEAR and can_spend_activity_energy(5,1)

func train() -> bool:
	if not can_train():
		return false
	trained = true
	workouts_year += 1
	training_total += 1
	if capacity < MAX_ENERGY:
		training_progress += 1
	_catalog_once("train","%d.%d" % [age,workouts_year])
	energy -= 1
	_adjust_stress(-4)
	save_state()
	return true

func can_do_annual(action: String) -> bool:
	if not ANNUAL.has(action):
		return false
	var activity: Dictionary = ANNUAL[action]
	return place == activity.place and annual_activity_status(action).is_empty()

func annual_activity_status(action: String) -> String:
	var activity: Dictionary = ANNUAL[action]
	if age < activity.age:
		return "%d세부터" % activity.age
	if resolved or life_ended:
		return "올해 마감"
	if action in annual_done:
		return "올해 완료"
	if cash < int(ACTIVITY_EXPENSE.get(action,0)):
		return "현금 부족"
	if action == "rest":
		return "지금은 휴식이 필요 없어요" if stress == 0 else ""
	if not can_spend_activity_energy(activity.age,activity.cost):
		return "행동력 부족"
	return ""

func can_spend_activity_energy(minimum_age: int, cost: int) -> bool:
	# Leave enough energy to take a required counseling choice before closing age 17.
	var reserve := 1 if age == 17 and choice == "" else 0
	return age >= minimum_age and not life_ended and not resolved and energy >= cost + reserve

func do_annual(action: String) -> bool:
	if not can_do_annual(action):
		return false
	var activity: Dictionary = ANNUAL[action]
	annual_done.append(action)
	annual_counts[action] = int(annual_counts.get(action,0)) + 1
	energy -= int(activity.cost)
	_adjust_stress(int(ACTIVITY_STRESS[action]))
	if ACTIVITY_EXPENSE.has(action):
		_record_money(activity.name,-int(ACTIVITY_EXPENSE[action]))
	match action:
		"friend": network_points += 2
		"network": network_points += 1 + mini(NETWORK_STYLE_BONUS_CAP,presentation)
		"style": presentation += 1
	if action == "work":
		annual_gross = gross_work_pay()
		var net := annual_gross
		if is_employed():
			net = floori(annual_gross * 0.45)
		_record_money("직장 근로소득" if is_employed() else "아르바이트",net,annual_gross)
	save_state()
	return true

func _adjust_stress(amount: int) -> void:
	stress = clampi(stress + amount,0,MAX_STRESS)

func school_choice_for(year: int) -> Dictionary:
	for index in range(history.size()-1,-1,-1):
		var row: Dictionary = history[index]
		if int(row.get("age",-1)) == year and row.get("chapter","") in ["grade_choice","high_school"]:
			return row
	return {}

func high_school_path() -> String:
	return str(school_choice_for(15).get("school",""))

func can_choose_grade() -> bool:
	return age in range(7,19) and place in ["school","room"] and can_spend_activity_energy(7,1) and school_choice_for(age).is_empty()

func choose_high_school(path: String) -> bool:
	if age != 15 or not SchoolPaths.HIGH_SCHOOLS.has(path) or not can_choose_grade():
		return false
	energy -= 1
	history.append({"age":age,"chapter":"high_school","title":"고등학교 진학",
		"detail":SchoolPaths.HIGH_SCHOOLS[path][0],"school":path})
	save_state()
	return true

func choose_grade_activity(index: int) -> bool:
	var choices: Array = SchoolPaths.GRADES.get(age,[])
	if not can_choose_grade() or index < 0 or index >= choices.size():
		return false
	var option: Array = choices[index]
	energy -= 1
	match option[1]:
		"study": annual_counts["study"] = int(annual_counts.get("study",0)) + 1
		"train":
			training_total += 1
			if capacity < MAX_ENERGY:
				training_progress += 1
		"friend":
			network_points += 2
			annual_counts["friend"] = int(annual_counts.get("friend",0)) + 1
		"style": presentation += 1
	history.append({"age":age,"chapter":"grade_choice","title":SchoolPaths.grade_name(age),
		"detail":"%s · %s" % [option[0],SchoolPaths.EFFECT_LABELS[option[1]]]})
	save_state()
	return true

func gross_work_pay() -> int:
	var study_experience := maxi(0,int(annual_counts.get("study",0))-2)
	var experience_bonus := minf(0.25,study_experience*0.025) if is_employed() else 0.0
	return roundi(hourly_wage()*work_hours()*(1.0+experience_bonus))

func choose_year_goal(goal: String) -> bool:
	if not can_choose_year_goal() or not YEAR_GOALS.has(goal):
		return false
	if goal == "work" and age < ANNUAL.work.age:
		return false
	year_goal = goal
	save_state()
	return true

func can_choose_year_goal() -> bool:
	return age >= 5 and not resolved and not life_ended and year_goal == "" and annual_done.is_empty() and workouts_year == 0

func year_goal_met() -> bool:
	match year_goal:
		"": return false
		"train": return workouts_year >= 2
		"reserve": return operating_result() >= 100000
	return year_goal in annual_done

func operating_result() -> int:
	var total := 0
	for index in range(ledger.size()-1,-1,-1):
		var row: Dictionary = ledger[index]
		if int(row.year) != BIRTH_YEAR+age:
			break
		if not row.get("transfer",false):
			total += int(row.amount)
	return total

func _close_year_accounts() -> void:
	var entries := PackedStringArray()
	if year_goal_met():
		goals_met += 1
		_adjust_stress(-8)
		entries.append("올해 목표 달성")
	if savings > 0:
		var interest := savings / 50
		savings += interest
		entries.append("예금 이자 +" + format_won(interest))
	if debt > 0:
		var interest := ceili(debt * 0.06)
		var paid := mini(cash,interest)
		if paid > 0:
			_record_money("대출 이자",-paid)
		debt += interest-paid
		entries.append("대출 이자 " + format_won(interest))
		if paid < interest:
			entries.append("미납 이자 " + format_won(interest-paid) + " 원금에 반영")
	var rent := annual_rent()
	if rent > 0:
		if cash < rent:
			_record_money("주거 보증금 반환",home_deposit(),0,0,true)
			housing = ""
			entries.append("월세를 정산하고 가족 집으로 돌아옴")
		var paid := mini(cash,rent)
		_record_money("올해 월세",-paid)
		if paid < rent:
			debt += rent-paid
			entries.append("미납 월세 " + format_won(rent-paid) + " 생활 채무에 반영")
		entries.append("월세 " + format_won(rent))
	_adjust_stress(-10)
	previous_year_summary = " · ".join(entries)

func loan_offer() -> int:
	var ceiling := mini(5000000,int(annual_counts.get("work",0))*150000)
	return mini(1000000,maxi(0,ceiling-debt))

func bank_amount(action: String) -> int:
	if age < 20 or place != "bank" or resolved or life_ended:
		return 0
	match action:
		"deposit": return cash / 4 if cash >= 4000 and action not in annual_done else 0
		"withdraw": return savings if savings > 0 and action not in annual_done else 0
		"borrow": return loan_offer() if action not in annual_done else 0
		"repay": return mini(debt,cash)
	return 0

func banking(action: String) -> bool:
	var amount := bank_amount(action)
	if amount <= 0:
		return false
	match action:
		"deposit":
			savings += amount
			_record_money("예금 적립",-amount,0,0,true)
		"withdraw":
			savings -= amount
			_record_money("예금 해지",amount,0,0,true)
		"borrow":
			debt += amount
			_record_money("대출 실행",amount,0,0,true)
		"repay":
			debt -= amount
			_record_money("대출 상환",-amount,0,0,true)
	if action != "repay":
		annual_done.append(action)
	save_state()
	return true

func home_name() -> String:
	if housing == "" and age < 21:
		return "부모님 집"
	if housing == "" and age <= 23 and ((route == "owner" and deposit >= 60) or workshop_ready):
		return "기숙사"
	return HOMES[housing].name

func home_deposit() -> int:
	return int(HOMES[housing].deposit)

func annual_rent() -> int:
	if housing == "support" and age == 21:
		return 0
	return int(HOMES[housing].rent)*12

func can_move_home(next_home: String) -> bool:
	if age < 22 or place != "room" or next_home in [housing,"support"] or not HOMES.has(next_home):
		return false
	var home: Dictionary = HOMES[next_home]
	return (can_spend_activity_energy(22,1) and "move" not in annual_done
		and cash + home_deposit() >= int(home.deposit) + int(home.rent)*12)

func move_home(next_home: String) -> bool:
	if not can_move_home(next_home):
		return false
	var balance := home_deposit() - int(HOMES[next_home].deposit)
	housing = next_home
	energy -= 1
	annual_done.append("move")
	if balance != 0:
		_record_money("이사 보증금 정산",balance,0,0,true)
	save_state()
	return true

static func pocket_money_for(year_age: int) -> int:
	if year_age in range(6,13):
		return 60000
	if year_age in range(13,16):
		return 120000
	if year_age in range(16,19):
		return 240000
	return 0

func hourly_wage() -> int:
	return int(HOURLY_WAGE.get(mini(BIRTH_YEAR+age,2026),0))

func is_employed() -> bool:
	if career_credential:
		return true
	if age >= 21 and route == "owner" and deposit >= 60:
		return true
	if age >= 24 and route == "jiyun" and workshop_ready and int(annual_counts.get("study",0)) >= 3:
		return true
	return age >= 22 and int(annual_counts.get("work",0)) >= 4 and network_points >= REEMPLOYMENT_NETWORK_GOAL

func work_hours() -> int:
	if is_employed():
		return 209*12
	return 80 if age >= 18 else 40

func intelligence() -> int:
	return int(annual_counts.get("study",0)) + (2 if age >= 5 and childhood_support == "growth" else 0)

func investment_probability() -> float:
	return minf(INVESTMENT_MAX_CHANCE,INVESTMENT_BASE_CHANCE+INVESTMENT_STUDY_BONUS*intelligence())

func can_invest() -> bool:
	return age >= 20 and place == "bank" and not life_ended and not resolved and energy >= 1 and cash >= 1000 and "investment" not in annual_done

func investment_stake(percent: int) -> int:
	return floori(float(cash)*percent/100)

func invest(percent: int) -> bool:
	if not can_invest() or percent not in INVEST_FRACTIONS:
		return false
	var stake := investment_stake(percent)
	var won := investment_roll < investment_probability()
	var profit := roundi(stake*(0.30 if won else -0.25))
	energy -= 1
	annual_done.append("investment")
	_record_money("모의 투자 수익" if won else "모의 투자 손실",profit,0,stake)
	save_state()
	return true

func _record_money(label: String,amount: int,gross := 0,stake := 0,transfer := false) -> void:
	cash += amount
	ledger.append({"year":BIRTH_YEAR+age,"label":label,"amount":amount,"gross":gross,"stake":stake,"transfer":transfer})

func format_won(amount: int) -> String:
	return format_number(amount) + "원"

func format_number(amount: int) -> String:
	var digits := str(absi(amount))
	var formatted := ""
	for index in range(digits.length()):
		if index > 0 and (digits.length()-index)%3 == 0:
			formatted += ","
		formatted += digits[index]
	return ("-" if amount < 0 else "") + formatted

func can_run_for_office() -> bool:
	if age < 25 or place != "journal" or life_ended or resolved or energy < 2 or public_role >= 3:
		return false
	return age >= int(PUBLIC_AGE[public_role]) and int(annual_counts.get("service",0)) >= int(PUBLIC_SERVICE[public_role]) and (last_election_age < 0 or age-last_election_age >= 4)

func run_for_office() -> bool:
	if not can_run_for_office():
		return false
	energy -= 2
	last_election_age = age
	var support := minf(0.74,0.42+0.012*int(annual_counts.get("service",0)))
	if public_roll < support:
		public_role += 1
		career_result = "%s 당선" % PUBLIC_ROLES[public_role]
	else:
		career_result = "선거에서 떨어졌다. 지역에서 시작한 일은 이어갈 수 있다."
	save_state()
	return true

func business_start_age() -> int:
	return 25 if route == "founder" and has_first_contract() else 30

func can_expand_business() -> bool:
	if age < business_start_age() or place != "school" or life_ended or resolved or energy < 2 or business_level >= BUSINESS_LEVELS.size()-1:
		return false
	return int(annual_counts.get("work",0)) >= 10 and cash >= int(BUSINESS_COST[business_level]) and profitable_years >= int(BUSINESS_WINS[business_level]) and "business" not in annual_done

func expand_business() -> bool:
	if not can_expand_business():
		return false
	energy -= 2
	annual_done.append("business")
	_record_money("사업 준비비",-int(BUSINESS_COST[business_level]))
	business_level += 1
	career_result = "%s 단계에 들어섰다." % BUSINESS_LEVELS[business_level]
	save_state()
	return true

func operate_business() -> bool:
	if business_level < 1 or place != "school" or life_ended or resolved or energy < 2 or "business" in annual_done:
		return false
	energy -= 2
	annual_done.append("business")
	if business_roll < minf(0.76,0.55+int(annual_counts.get("study",0))*0.012):
		profitable_years += 1
		_record_money("사업 운영 이익",business_level*4200000)
		career_result = "올해는 비용을 내고 이익을 남겼다."
	else:
		var loss := business_level*3000000
		_record_money("사업 운영 손실",-mini(cash,loss))
		career_result = "매출이 비용을 따라가지 못했다."
		if cash == 0:
			business_level = 0
			profitable_years = 0
			career_result = "운영비를 감당하지 못해 사업을 접었다. 다시 일자리를 구할 수 있다."
	save_state()
	return true

func rank_season_code(date: Dictionary = {}) -> String:
	if date.is_empty():
		date = Time.get_date_dict_from_system()
	var monday_index := posmod(int(date.weekday)+6,7)
	var first_day_index := posmod(monday_index-int(date.day)+1,7)
	var week := 1+(int(date.day)-1+first_day_index)/7
	return "%02d%02d%02d" % [int(date.year)%100,int(date.month),week]

func item_points(counts: Dictionary) -> int:
	var score := 0
	for item_id in range(Catalog.GROUPS.size()*5):
		var item := Catalog.item(item_id)
		if int(counts.get(item.metric,0)) >= int(item.target):
			score += [1,3,5][int(item.tier)]
	return score

func _ensure_rank_samples() -> void:
	var season := rank_season_code()
	if _rank_sample_season == season:
		return
	_rank_sample_season = season
	_rank_samples.clear()
	var sample_rng := RandomNumberGenerator.new()
	sample_rng.seed = 19901220+int(season)
	var names := RankNames.build(RANK_SAMPLE_COUNT)
	for i in range(RANK_SAMPLE_COUNT):
		var age_band := sample_rng.randf()
		var asset_band := sample_rng.randf()
		_rank_samples.append({
			"name":names[i],
			"age":1+floori(pow(age_band,1.25)*85.0),
			"wealth":10000+roundi(pow(asset_band,4.5)*210000000),
			"friend":2+roundi(pow(sample_rng.randf(),2.6)*175.0),
			"items":4+roundi(pow(sample_rng.randf(),2.8)*236.0),
		})

func live_ranks() -> Dictionary:
	_ensure_rank_samples()
	var asset_value := net_assets()
	var collected := item_points(catalog_counts)
	var age_position := 1
	var asset_position := 1
	var friend_position := 1
	var item_position := 1
	for sample in _rank_samples:
		age_position += int(sample.age > age)
		asset_position += int(sample.wealth > asset_value)
		friend_position += int(sample.friend > network_points)
		item_position += int(sample.items > collected)
	return {"age":age_position,"wealth":asset_position,"friend":friend_position,"items":item_position}

func live_rank_summary() -> String:
	var position := live_ranks()
	return "샘플 비교 · 나이 %s위 · 순자산 %s위" % [format_number(position.age),format_number(position.wealth)]

func ranking(metric: String, include_samples := false) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var benchmarked := include_samples and metric in SEASON_METRICS
	for slot in range(SAVE_SLOTS):
		if benchmarked and slot != active_slot:
			continue
		var data := _snapshot() if slot == active_slot else _read_slot(slot)
		if data.is_empty():
			continue
		var counts: Dictionary = data.get("annual_counts",{})
		var collected_counts: Dictionary = catalog_counts if slot == active_slot else data.get("catalog",{}).get("counts",{})
		var scores := {
			"age":int(data.get("age",0)),
			"wealth":_net_assets(data),
			"training":int(data.get("training_total",0)),
			"study":int(counts.get("study",0))+(2 if int(data.get("age",0)) >= 5 and data.get("childhood_support","") == "growth" else 0),
			"friend":int(data.get("network_points",int(counts.get("friend",0))*2)),
			"items":item_points(collected_counts),
			"public":int(data.get("public_role",0)),
			"business":int(data.get("business_level",0))
		}
		entries.append({"slot":slot+1,"score":scores.get(metric,0)})
	if benchmarked:
		_ensure_rank_samples()
		for index in range(_rank_samples.size()):
			entries.append({"slot":SAVE_SLOTS+index+1,"score":_rank_samples[index][metric],"sample":index+1,
				"name":_rank_samples[index].name})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.score > b.score if a.score != b.score else a.slot < b.slot
	)
	return entries

func net_assets() -> int:
	return cash + savings + deposit*10000 + home_deposit() - debt

func _net_assets(data: Dictionary) -> int:
	var liquid := int(data.get("cash",int(data.get("work_savings",0))*10000))
	var home: Dictionary = HOMES.get(data.get("housing",""),HOMES[""])
	return liquid + int(data.get("savings",0)) + int(data.get("deposit",0))*10000 + int(home.deposit) - int(data.get("debt",0))

func choose_crisis_memory(habit: String) -> bool:
	if age != 8 or crisis_habit != "" or habit not in ["budget","library"]:
		return false
	crisis_habit = habit
	save_state()
	return true

func preparation_cost(action: String) -> int:
	var prepared_from_oracle := fate_ready("growth")
	var school := high_school_path()
	var school_practice := school == "general" and action == "repair"
	var school_research := school == "science" and action == "order"
	return 1 if prepared_from_oracle or school_practice or school_research or (action == "order" and crisis_habit == "library") else 2

func university_eligible() -> bool:
	return shared_order or fate_ready("bonds")

func prepare(action: String) -> bool:
	var cost := preparation_cost(action)
	if age != 18 or place != "school" or resolved or energy < cost:
		return false
	match action:
		"repair":
			if repair_practice:
				return false
			repair_practice = true
			deposit = 30 if crisis_habit == "budget" else 20
		"order":
			if shared_order:
				return false
			shared_order = true
		_:
			return false
	energy -= cost
	save_state()
	return true

func career_action_cost() -> int:
	return 1 if route == "jiyun" and high_school_path() == "autonomous" else 2

func has_first_contract() -> bool:
	for row in history:
		if row.get("chapter","") == "first_contract":
			return true
	return false

func contract_status() -> String:
	if network_points < CONTRACT_NETWORK:
		return "인연 %d 필요 · 현재 %d" % [CONTRACT_NETWORK,network_points]
	if cash < CONTRACT_COST:
		return "재료비 %s 필요" % format_won(CONTRACT_COST)
	if not can_spend_activity_energy(20,2):
		return "행동력 2점 필요"
	return ""

func _fulfill_contract() -> void:
	_record_money("소규모 주문 재료비",-CONTRACT_COST)
	_record_money("소개받은 주문 대금",CONTRACT_REVENUE,CONTRACT_REVENUE)
	annual_counts["work"] = int(annual_counts.get("work",0)) + 1
	career_result = "소개받은 주문을 마쳤다. 재료비를 빼고 %s을 남겼다." % format_won(CONTRACT_REVENUE-CONTRACT_COST)

func take_small_contract() -> bool:
	if route != "founder" or age < 22 or place != "school" or business_level > 0 or "business" in annual_done or not contract_status().is_empty():
		return false
	energy -= 2
	annual_done.append("business")
	_fulfill_contract()
	if not has_first_contract():
		history.append({"age":age,"chapter":"first_contract","title":"첫 주문","detail":career_result})
	save_state()
	return true

func finish_preparation() -> bool:
	var cost := career_action_cost()
	if age != 20 or place != "room" or resolved or energy < cost or route == "" or (route == "jiyun" and not university_eligible()):
		return false
	if route == "founder" and not contract_status().is_empty():
		return false
	energy -= cost
	if route == "owner":
		deposit += 40
	elif route == "jiyun":
		workshop_ready = true
	elif route == "founder":
		_fulfill_contract()
		history.append({"age":age,"chapter":"first_contract","title":"첫 주문","detail":career_result})
	return reveal()

func door_outcome() -> Dictionary:
	if housing == "support" and age == 21:
		return {"place":"청년 임대방","companion":"부모님",
			"text":"부모님과 챙겨 둔 서류로 청년 임대방에 들어갔다. 가족과 살던 집의 짐을 마지막으로 나눠 옮겼다."}
	if route == "owner" and deposit >= 60:
		if birth_dorm_support_used() > 0:
			return {"place":"회사 기숙사","companion":"회사 동료",
				"text":"두 살 때 이어 둔 돌봄 덕에 첫 달 생활비를 채웠다. 현장실습 선배가 회사 기숙사까지 상자를 함께 옮겼다."}
		return {"place":"회사 기숙사", "companion":"회사 동료",
			"text":"현장실습에서 만난 선배가 짐을 함께 옮겨 줬다. 회사 기숙사에 짐을 풀고 실습과 아르바이트로 모은 돈은 첫 달 생활비로 남겼다."}
	if route == "jiyun" and workshop_ready:
		return {"place":"대학교 기숙사", "companion":"지윤",
			"text":"수업을 함께 준비했던 지윤이 이사를 도왔다. 기숙사에 노트와 옷가지를 풀고 다음 주 예정표를 붙였다."}
	if route == "founder":
		return {"place":"부모님이 이사한 집","companion":"부모님",
			"text":"가족과 새집에 짐을 풀었다. 집에서 작은 주문을 맡으며 작업실을 마련할 돈을 모으기로 했다."}
	return {"place":"부모님이 이사한 집", "companion":"부모님",
		"text":"부모님과 새집에 짐을 풀었다. 시간을 들여 다음 학기나 채용 일정을 다시 찾아보기로 했다."}

func witness_door() -> bool:
	if age != 21 or not resolved or door_seen:
		return false
	door_seen = true
	save_state()
	return true

func can_fund_dorm() -> bool:
	return (age == 21 and place == "room" and resolved and door_seen and route == "owner"
		and housing != "support" and deposit >= 40 and deposit < 60
		and (fate_ready("wealth") or birth_dorm_discount() > 0) and cash >= dorm_top_up())

func _dorm_balance_before_birth_support() -> int:
	var discount := 50000 if fate_ready("wealth") and fate_preparation.has("guide") else 0
	return maxi(0,(60-deposit)*10000-discount)

func birth_dorm_discount() -> int:
	if age != 21 or route != "owner" or childhood_support == "" or childhood_support != childhood_omen():
		return 0
	return mini(birth_support_limit(),_dorm_balance_before_birth_support())

func birth_dorm_support_used() -> int:
	for row in ledger:
		if row.label == BIRTH_SUPPORT_ENTRY and int(row.year) == BIRTH_YEAR+21:
			return int(row.amount)
	return 0

func dorm_top_up() -> int:
	return _dorm_balance_before_birth_support()-birth_dorm_discount()

func fund_dorm() -> bool:
	if not can_fund_dorm():
		return false
	var support := birth_dorm_discount()
	var balance := _dorm_balance_before_birth_support()
	if support > 0:
		_record_money(BIRTH_SUPPORT_ENTRY,support,0,0,true)
	_record_money("기숙사 첫 생활비 적립",-balance,0,0,true)
	deposit = 60
	save_state()
	return true

func can_choose_supported_home() -> bool:
	return age == 21 and place == "room" and resolved and door_seen and housing == "" and fate_ready("change") and birth_dorm_support_used() == 0

func choose_supported_home() -> bool:
	if not can_choose_supported_home():
		return false
	housing = "support"
	save_state()
	return true

func witness_later_event() -> bool:
	if age != MENTOR_AGE or not resolved or later_event_seen:
		return false
	later_event_seen = true
	network_points += 3
	history.append({"age":age,"chapter":"mentor"})
	save_state()
	return true

func accept_late_opportunity() -> bool:
	if place != "room" or not LATER_DECADES.has(age-1) or not can_spend_activity_energy(age,1) or "fate_opportunity" in annual_done or "relocation_declined" in annual_done:
		return false
	energy -= 1
	annual_done.append("fate_opportunity")
	match age:
		42:
			var previous_home := home_name()
			var returned := home_deposit()
			if home_deposit() > 0:
				_record_money("이사 보증금 반환",home_deposit(),0,0,true)
			housing = "support"
			history.append({"age":age,"choice":"relocation","before":previous_home,"after":home_name(),"returned":returned})
		52: career_credential = true
		62:
			network_points += 2
			_record_money("도서관 수업 활동비",300000)
		72:
			network_points += 3
			_adjust_stress(-25)
		82: _record_money("동네 생활 지원",200000)
	if age != 42:
		history.append({"age":age,"chapter":"late_opportunity","detail":str(LATER_DECADES[age-1][2])})
	save_state()
	return true

func decline_relocation() -> bool:
	if place != "room" or resolved or life_ended or not awaiting_relocation_choice():
		return false
	annual_done.append("relocation_declined")
	history.append({"age":age,"choice":"relocation","before":home_name(),"after":home_name(),"returned":0})
	save_state()
	return true

func awaiting_relocation_choice() -> bool:
	return age == 42 and "fate_opportunity" not in annual_done and "relocation_declined" not in annual_done

func relocation_outcome() -> Dictionary:
	for index in range(history.size()-1,-1,-1):
		var row := history[index]
		if int(row.get("age",-1)) == 42 and row.get("choice","") == "relocation":
			return row
	return {}

func choose_career(recipient: String) -> bool:
	if place != "room" or age != 19 or resolved or route != "" or not CAREER_NAMES.has(recipient):
		return false
	route = recipient
	save_state()
	return true

func can_equip() -> bool:
	return not life_ended

func toggle_coat() -> bool:
	if not coat_unlocked or not can_equip():
		return false
	coat_worn = not coat_worn
	save_state()
	return true

func can_swap() -> bool:
	return place == "tarot" and coat_worn and not swapped and not resolved and is_oracle_age() and topic != "" and not oracle_choice_pending()

func prior_reading() -> Dictionary:
	for index in range(history.size()-1,-1,-1):
		var row := history[index]
		if row.get("topic","") == topic and int(row.get("age",0)) < age:
			return row
	return {}

func select_topic(id: String) -> bool:
	if not can_open_tarot() or topic != "" or not TOPICS.has(id):
		return false
	topic = id
	_fill_oracle_fan()
	save_state()
	return true

func can_open_tarot() -> bool:
	return place == "tarot" and is_oracle_age() and not resolved and not life_ended

func is_oracle_age() -> bool:
	return age == (0 if birth_oracle else 1) or age in ORACLE_AGES

func year_location() -> String:
	if age == 0 and birth_oracle:
		return "tarot"
	return "room" if is_oracle_age() or age in [19,20,42] else "school"

func next_oracle_age() -> int:
	if not birth_oracle and age < 1:
		return 1
	for scheduled_age in ORACLE_AGES:
		if scheduled_age > age:
			return scheduled_age
	return -1

func _fill_oracle_fan() -> void:
	var available: Array[int] = []
	for index in range(ARCANA.size()):
		if index not in oracle_fan:
			available.append(index)
	var draw_rng := RandomNumberGenerator.new()
	draw_rng.seed = fate_seed + age*104729 + TOPICS.keys().find(topic)*491
	while not available.is_empty():
		var choice_index := draw_rng.randi_range(0,available.size()-1)
		oracle_fan.append(available.pop_at(choice_index))

func oracle_choice_pending() -> bool:
	return not oracle_fan.is_empty() and oracle_picks.size() < 3

func pick_oracle_card(position: int) -> bool:
	if not can_open_tarot() or not oracle_choice_pending():
		return false
	if position < 0 or position >= oracle_fan.size() or position in oracle_picks:
		return false
	oracle_picks.append(position)
	if oracle_picks.size() == 3:
		hand.clear()
		for card_position in oracle_picks:
			hand.append(oracle_fan[card_position])
	save_state()
	return true

func continuity_text() -> String:
	if age in [0,1]:
		var near_omen: String = {
			"growth":"함께 첫 이야기를 읽어 줄 사람이 나타난다. 그 시간을 받아들이면 배우는 속도가 달라진다.",
			"bonds":"늘 지나치던 집과 가까워질 기회가 온다. 함께 맡긴 일이 오래 갈 인연으로 이어진다.",
			"wealth":"가족이 함께 궁리하면 매달 쓰던 돈 일부를 네 앞으로 남겨 둘 수 있다.",
			"change":"평소에 가 보지 않던 곳에서 또래들과 놀 수 있다. 함께 뛰어논 시간이 앞으로의 체력이 된다.",
		}[topic]
		return near_omen + " " + str(CLUES[topic][0])
	if LATER_DECADES.has(age):
		return str(LATER_DECADES[age][0])
	return str(CLUES[topic][ORACLE_AGES.find(age)+1])

func forecast_window() -> String:
	match age:
		0,1: return "2세 초여름 · 가족의 선택"
		11: return str(EARLY_FORECAST[topic].window)
		21: return "올해 가을"
		31: return "올해 늦가을"
		51,81: return "다음 해 가을"
	return "다음 해 상반기"

func fate_progress() -> int:
	if fate_preparation.is_empty():
		return 0
	var forecast: Dictionary = EARLY_FORECAST[fate_preparation.topic]
	var checkpoint_credit := int(fate_preparation.get("checkpoint","") == "prepare")
	return clampi(int(annual_counts.get(forecast.counter,0))-int(fate_preparation.baseline)+checkpoint_credit,0,fate_goal())

func choose_fate_checkpoint(choice_id: String) -> bool:
	if age != 15 or place not in ["room","school"] or fate_preparation.is_empty() or fate_preparation.has("checkpoint"):
		return false
	if choice_id not in ["prepare","cash"] or not can_spend_activity_energy(15,1):
		return false
	if choice_id == "prepare" and fate_progress() >= fate_goal():
		return false
	energy -= 1
	fate_preparation.checkpoint = choice_id
	if choice_id == "cash":
		_record_money("주말 일손 돕기",hourly_wage()*12)
	var selected := str(FATE_CHECKPOINT[fate_preparation.topic]) if choice_id == "prepare" else "주말 일손을 돕고 현금을 받았다"
	history.append({"age":age,"chapter":"fate_checkpoint","detail":selected})
	save_state()
	return true

func fate_goal() -> int:
	if fate_preparation.is_empty():
		return 0
	var target := int(EARLY_FORECAST[fate_preparation.topic].goal)
	return maxi(1,target-int(fate_preparation.has("guide")))

func fate_cash_goal() -> int:
	return 150000 if fate_preparation.has("guide") else 200000

func fate_ready(track: String) -> bool:
	if fate_preparation.get("topic","") != track:
		return false
	var forecast: Dictionary = EARLY_FORECAST[track]
	if age > forecast.at or fate_progress() < fate_goal():
		return false
	return track != "wealth" or cash >= fate_cash_goal()

func reveal_oracle() -> bool:
	if not can_open_tarot() or topic == "" or oracle_choice_pending():
		return false
	var dorm_support := opening_card_support()
	note = continuity_text()
	note_source = "신탁"
	resolved = true
	if age == 11:
		var forecast: Dictionary = EARLY_FORECAST[topic]
		fate_preparation = {"topic":topic,"baseline":int(annual_counts.get(forecast.counter,0))}
		for card in hand:
			if card in PREPARATION_GUIDES[topic]:
				fate_preparation.guide = ARCANA[card]
				break
	var names: Array = hand.map(func(card: int) -> String: return ARCANA[card])
	var reading := {"age":age,"topic":topic,"cards":names,"note":note,"source":note_source}
	if age == 0:
		reading.dorm_support = dorm_support
	history.append(reading)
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
		"trained":trained,"workouts_year":workouts_year,"training_progress":training_progress,
		"training_total":training_total,"annual_counts":annual_counts,"annual_done":annual_done,
		"cash":cash,"ledger":ledger,"annual_gross":annual_gross,"investment_roll":investment_roll,
		"stress":stress,"network_points":network_points,"presentation":presentation,
		"savings":savings,"debt":debt,"housing":housing,"year_goal":year_goal,"goals_met":goals_met,"previous_year_summary":previous_year_summary,
		"fate_preparation":fate_preparation,"career_credential":career_credential,"childhood_support":childhood_support,
		"recent_conversations":recent_conversations,
		"public_roll":public_roll,"business_roll":business_roll,"public_role":public_role,
		"last_election_age":last_election_age,"business_level":business_level,
		"profitable_years":profitable_years,"career_result":career_result,
		"fate_seed":fate_seed,"family_profile":family_profile,"fate_end_age":fate_end_age,"life_ended":life_ended,
		"birth_oracle":birth_oracle,
		"resolved":resolved,"success":success,"route":route,
		"hand":hand,"swapped":swapped,"coat_unlocked":coat_unlocked,"coat_worn":coat_worn,
		"oracle_fan":oracle_fan,"oracle_picks":oracle_picks,
		"history":history,"endings":endings,"inventory":inventory.to_json(),
		"note":note,"note_source":note_source,"topic":topic,"life_id":life_id,
		"repair_practice":repair_practice,"shared_order":shared_order,"deposit":deposit,
		"workshop_ready":workshop_ready,"crisis_habit":crisis_habit,"door_seen":door_seen,"later_event_seen":later_event_seen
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
					if card in ARCANA:
						catalog_cards[str(card)] = true
			topics[question] = int(topics.get(question,0)) + 1
			readings += 1
		elif year >= 17 and year <= 20:
			_catalog_once("stories",str(year))
	catalog_counts["card_count"] = catalog_cards.size()
	if topics.size() == TOPICS.size():
		_catalog_once("all_topics","life")
	if readings >= 4 and topics.size() == 1:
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
	catalog_counts["both_homes"] = mini(
		int(catalog_counts.get("owner_home",0)),int(catalog_counts.get("jiyun_home",0))
	)

func toggle_relic(id: int) -> bool:
	if not can_equip() or id < 0 or id >= Catalog.GROUPS.size()*5:
		return false
	var entry := Catalog.item(id)
	if int(catalog_counts.get(entry.metric,0)) < int(entry.target):
		return false
	var slot := Catalog.gear_slot(id)
	if int(equipped_relics.get(slot,-1)) == id:
		equipped_relics.erase(slot)
	else:
		equipped_relics[slot] = id
	save_state()
	return true

func _slot_path(slot: int) -> String:
	return SAVE_PATH if slot == 0 else "user://tarot_letter_day.slot%d.json" % (slot + 1)

func _read_slot(slot: int) -> Dictionary:
	if _test_mode:
		return _test_saves.get(slot,{}).duplicate(true)
	var path := _slot_path(slot)
	if FileAccess.file_exists(path):
		var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if value is Dictionary and value.has("age"):
			return value
	return {}

func slot_summary(slot: int) -> Dictionary:
	var data := _read_slot(slot)
	if data.is_empty() and not _test_mode and FileAccess.file_exists(_slot_path(slot)):
		return {"age":-1,"unreadable":true}
	return {"age":age if slot == active_slot else int(data.get("age",-1)),"unreadable":false}

func switch_slot(slot: int) -> bool:
	if slot < 0 or slot >= SAVE_SLOTS or slot == active_slot:
		return false
	var next := _read_slot(slot)
	if next.is_empty() and not _test_mode and FileAccess.file_exists(_slot_path(slot)):
		return false
	var outgoing := slot_summary(active_slot)
	if not awaiting_resume_choice and not outgoing.unreadable and not save_state():
		return false
	active_slot = slot
	awaiting_resume_choice = false
	open_friend_on_arrival = false
	if next.is_empty():
		coat_unlocked = false
		coat_worn = false
		endings.clear()
		catalog_counts.clear()
		catalog_cards.clear()
		catalog_places.clear()
		equipped_relics.clear()
		inventory.from_json(_empty_inventory)
		new_life()
	else:
		_load_state(next)
	if not _test_mode:
		var preferences := ConfigFile.new()
		preferences.set_value("saves","active",active_slot)
		if preferences.save(SLOT_PREFS) != OK:
			push_warning("Could not remember the active life slot.")
	return true

func save_state() -> bool:
	_track_collection()
	var data := _snapshot()
	data["catalog"] = {"counts":catalog_counts,"marks":catalog_marks,"cards":catalog_cards,
		"places":catalog_places,"equipment":equipped_relics}
	if _test_mode:
		_test_saves[active_slot] = data.duplicate(true)
		return true
	if slot_summary(active_slot).unreadable:
		push_warning("The existing life save could not be read.")
		return false
	var path := _slot_path(active_slot)
	var file := FileAccess.open(path + ".tmp",FileAccess.WRITE)
	if file == null:
		push_warning("Could not write the life save.")
		return false
	file.store_string(JSON.stringify(data))
	var write_failed := file.get_error() != OK
	file.close()
	if write_failed:
		push_warning("Could not write the life save.")
		return false
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(path + ".tmp"),
		ProjectSettings.globalize_path(path)
	)
	if error != OK:
		push_warning("Could not replace the life save.")
	return error == OK

func _load_state(value: Dictionary) -> void:
	var catalog: Dictionary = value.get("catalog",{})
	catalog_counts = catalog.get("counts",{})
	catalog_marks = catalog.get("marks",{})
	catalog_cards = catalog.get("cards",{})
	for card in catalog_cards.keys():
		if card not in ARCANA:
			catalog_cards.erase(card)
	catalog_places = catalog.get("places",{})
	equipped_relics.clear()
	var saved_equipment: Dictionary = catalog.get("equipment",{})
	var old_display := int(catalog.get("display",-1))
	if not catalog.has("equipment") and old_display >= 0 and old_display < Catalog.GROUPS.size()*5:
		saved_equipment[Catalog.gear_slot(old_display)] = old_display
	for slot in Catalog.GEAR_SLOTS:
		var id := int(saved_equipment.get(slot,-1))
		if id < 0 or id >= Catalog.GROUPS.size()*5 or Catalog.gear_slot(id) != slot:
			continue
		var entry := Catalog.item(id)
		if int(catalog_counts.get(entry.metric,0)) >= int(entry.target):
			equipped_relics[slot] = id
	_restore_state(value)
	_track_collection()

func _restore_state(data: Dictionary) -> void:
	history.clear()
	endings.clear()
	repair_practice = bool(data.get("repair_practice",false))
	shared_order = bool(data.get("shared_order",false))
	deposit = int(data.get("deposit",0))
	crisis_habit = str(data.get("crisis_habit",""))
	workshop_ready = bool(data.get("workshop_ready",false))
	door_seen = bool(data.get("door_seen",false))
	later_event_seen = bool(data.get("later_event_seen",false))
	life_id = str(data.get("life_id",life_id))
	place = str(data.get("place","school"))
	if place == "archive":
		place = "gym"
	if place not in ["school","gym","room","gear","avatar","journal","bank","tarot","relationships"]:
		place = "school"
	choice = str(data.get("choice",""))
	if choice not in ["","letter","promise"]:
		choice = ""
	age = int(data.get("age",17))
	if age < 0 or age > LAST_AGE:
		age = 17
	birth_oracle = bool(data.get("birth_oracle",age == 0))
	if age == 0 and not data.has("birth_oracle"):
		place = "tarot"
	capacity = clampi(int(data.get("capacity",START_ENERGY)),START_ENERGY,MAX_ENERGY)
	energy = clampi(int(data.get("energy",capacity)),0,capacity)
	roll = clampf(float(data.get("roll",roll)),0,1)
	trained = bool(data.get("trained",false))
	workouts_year = int(data.get("workouts_year",1 if trained else 0))
	training_progress = int(data.get("training_progress",workouts_year))
	training_total = int(data.get("training_total",catalog_counts.get("train",0)))
	annual_counts = data.get("annual_counts",{})
	annual_done.assign(data.get("annual_done",[]))
	cash = int(data.get("cash",int(data.get("work_savings",0))*10000))
	stress = clampi(int(data.get("stress",0)),0,MAX_STRESS)
	network_points = int(data.get("network_points",int(annual_counts.get("friend",0))*2))
	presentation = int(data.get("presentation",0))
	savings = maxi(0,int(data.get("savings",0)))
	debt = maxi(0,int(data.get("debt",0)))
	housing = str(data.get("housing",""))
	if not HOMES.has(housing):
		housing = ""
	year_goal = str(data.get("year_goal",""))
	if not YEAR_GOALS.has(year_goal):
		year_goal = ""
	goals_met = int(data.get("goals_met",0))
	previous_year_summary = str(data.get("previous_year_summary",""))
	recent_conversations.assign(data.get("recent_conversations",[]))
	ledger.assign(data.get("ledger",[]))
	annual_gross = int(data.get("annual_gross",0))
	investment_roll = float(data.get("investment_roll",data.get("roll",0.5)))
	public_roll = float(data.get("public_roll",0.5))
	business_roll = float(data.get("business_roll",0.5))
	public_role = clampi(int(data.get("public_role",0)),0,3)
	last_election_age = int(data.get("last_election_age",-1))
	business_level = clampi(int(data.get("business_level",0)),0,4)
	profitable_years = int(data.get("profitable_years",0))
	career_result = str(data.get("career_result",""))
	fate_seed = int(data.get("fate_seed",str(data.get("life_id",life_id)).hash()))
	family_profile = str(data.get("family_profile","steady"))
	fate_end_age = clampi(int(data.get("fate_end_age",LAST_AGE)),24,LAST_AGE)
	life_ended = bool(data.get("life_ended",false))
	topic = str(data.get("topic",""))
	if not TOPICS.has(topic):
		topic = ""
	if place == "room" and is_oracle_age() and topic != "" and not (age == 21 and door_seen):
		place = "tarot"
	resolved = bool(data.get("resolved",false)) and (choice != "" or topic != "" or age in [18,19,20])
	if not resolved and bool(data.get("researched",false)):
		energy = mini(energy + 1,capacity)
	success = bool(data.get("success",false)) and resolved
	route = str(data.get("route",""))
	if not CAREER_NAMES.has(route):
		route = ""
	swapped = bool(data.get("swapped",false))
	coat_unlocked = bool(data.get("coat_unlocked",resolved and not success))
	coat_worn = bool(data.get("coat_worn",false)) and coat_unlocked
	note = str(data.get("note",""))
	note_source = str(data.get("note_source",""))
	for row: Variant in data.get("history",[]):
		if row is Dictionary:
			history.append(row)
	fate_preparation = data.get("fate_preparation",{}).duplicate()
	if EARLY_FORECAST.has(fate_preparation.get("topic","")) and fate_preparation.has("baseline"):
		fate_preparation.baseline = maxi(0,int(fate_preparation.baseline))
	else:
		fate_preparation.clear()
		for row in history:
			if int(row.get("age",0)) == 11 and EARLY_FORECAST.has(row.get("topic","")):
				fate_preparation = {"topic":row.topic,"baseline":0}
				break
	career_credential = bool(data.get("career_credential",false))
	childhood_support = str(data.get("childhood_support",""))
	if not CHILDHOOD_SUPPORT.has(childhood_support):
		childhood_support = ""
	_restore_hand(data.get("hand",[]))
	oracle_fan.clear()
	oracle_picks.clear()
	if is_oracle_age() and topic != "":
		for card: Variant in data.get("oracle_fan",[]):
			var index := int(card)
			if index >= 0 and index < ARCANA.size() and index not in oracle_fan:
				oracle_fan.append(index)
		if not oracle_fan.is_empty():
			for position: Variant in data.get("oracle_picks",[]):
				var index := int(position)
				if index >= 0 and index < oracle_fan.size() and index not in oracle_picks and oracle_picks.size() < 3:
					oracle_picks.append(index)
			_fill_oracle_fan()
	if history.is_empty() and resolved:
		history.append({"age":age,"choice":choice,"success":success})
	for recipient: Variant in data.get("endings",[]):
		if CAREER_NAMES.has(recipient) and not endings.has(str(recipient)):
			endings.append(str(recipient))
	var inventory_data := str(data.get("inventory",""))
	inventory.from_json(_empty_inventory if inventory_data.is_empty() else inventory_data)

func _restore_hand(saved: Variant) -> void:
	if not saved is Array or saved.is_empty():
		return
	var retained: Array[int] = []
	for card in saved.slice(0,3):
		if (card is int or card is float) and int(card) in range(ARCANA.size()):
			retained.append(int(card))
	var prior_cards: Array = prior_reading().get("cards",[])
	var available: Array[int] = []
	for index in range(ARCANA.size()):
		if index not in retained and ARCANA[index] not in prior_cards:
			available.append(index)
	var checked: Array[int] = []
	for card in saved.slice(0,3):
		if (card is int or card is float) and int(card) in range(ARCANA.size()) and int(card) not in checked:
			checked.append(int(card))
		else:
			checked.append(available.pop_front())
	while checked.size() < 3:
		checked.append(available.pop_front())
	hand = checked
