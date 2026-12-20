extends SceneTree

const Catalog := preload("res://scripts/collection_catalog.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")

var state: Node
var screen: Control

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	state = root.get_node("DayState")
	screen = load("res://scenes/tarot_day.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	state.age = 17
	state.awaiting_resume_choice = true
	screen._render()
	assert(tap("설정"))
	assert(screen.settings_dialog.visible)
	assert(has_label("게임 버전 · " + str(ProjectSettings.get_setting("application/config/version"))))
	screen.settings_dialog.hide()
	assert(tap("17세 이어하기"))
	assert(state.age==17 and not state.awaiting_resume_choice)
	state.awaiting_resume_choice = true
	screen._render()
	assert(tap("0세부터 시작"))

	assert(state.age==0 and find_button("본인 사진 사용하기")!=null)
	assert(screen._scene_title()=="골목 끝 단칸방")
	assert(tap("본인 사진 사용하기"))
	if OS.get_name() == "Windows":
		assert(find_button("사진 찍기") != null)
	assert(tap("생애로 돌아가기"))
	var tier_sizes := [0,0,0]
	var achievements := {}
	var relics := {}
	for id in range(100):
		var entry := Catalog.item(id)
		assert(entry.target > 0 and not achievements.has(entry.achievement) and not relics.has(entry.relic))
		tier_sizes[entry.tier] += 1
		achievements[entry.achievement] = true
		relics[entry.relic] = true
	assert(tier_sizes == [50,30,20])
	var deck_regions := {}
	for arcana in range(-1,24):
		var art: AtlasTexture = OracleCard.artwork(arcana)
		assert(art.get_image().get_size() == OracleCard.CARD_SIZE and not deck_regions.has(art.region))
		deck_regions[art.region] = true
	assert(tap("유품"))
	assert(find_button("업적") != null)
	assert(not state.select_display_relic(0))
	assert(tap("학교"))
	var childhood_paths: Array[String] = []
	var age_atlas := Image.create_empty(512, 768, false, Image.FORMAT_RGBA8)
	var service := root.get_node("GameService")
	service.portrait_sheet = ImageTexture.create_from_image(age_atlas)
	for age in range(5):
		var texture: Texture2D = screen._default_portrait(age)
		assert(not childhood_paths.has(texture.resource_path))
		childhood_paths.append(texture.resource_path)
		var part: AtlasTexture = service.portrait_for(age)
		assert(part.region.position == Vector2(age % 4 * 128, int(age / 4.0) * 256))
	assert(service.portrait_for(5).region == service.portrait_for(9).region)
	assert(service.portrait_for(5).region != service.portrait_for(10).region)
	service.portrait_sheet = null
	assert(tap("1세로 가기"))
	assert(state.age==1)
	assert(not state.catalog_counts.is_empty())
	assert(state.select_display_relic(0) and state.display_relic == 0)
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("나는 어디에서 살게 될까?"))
	var initial_hand: Array[int]=state.hand.duplicate()
	screen._inspect_card(0)
	assert(screen.card_dialog.visible and screen.card_dialog.title == state.ARCANA[initial_hand[0]])
	screen.card_dialog.hide()
	assert(tap("이번 신탁 읽기"))
	var first: Dictionary=state.history.back()
	assert(first.age==1 and first.cards.size()==3 and not first.note.is_empty())
	assert(tap("2세로 가기"))
	for age in range(2,11):
		assert(state.age==age)
		assert(tap("%s세로 가기" % (age+1)))
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("나는 어디에서 살게 될까?"))
	assert(state.prior_reading().age==1)
	for card in state.hand:
		assert(card not in initial_hand)
	assert(tap("이번 신탁 읽기"))
	assert(first.note.contains("푸른 칠") and state.note.contains("마지막 상자"))
	assert(not state.note.contains("철거") and not state.note.contains("10월"))
	assert(tap("12세로 가기"))
	for age in range(12,17):
		assert(tap("%s세로 가기" % (age+1)))

	assert(tap("운동장"))
	assert(tap("체력 단련 · 행동력 2점"))
	assert(tap("학교"))
	assert(tap("지윤에게 말 걸기"))
	for i in range(4):
		assert(tap("계속"))
	assert(tap("편지 받기 · 행동력 1점"))
	assert(state.inventory.get_quantity("folded_letter")==1)
	assert(tap("내 방으로 가기"))
	state.roll = 0.8
	assert(tap("올해의 기록 남기기"))
	assert(not state.success)
	assert(tap("18세 시작"))
	assert(state.capacity == 4)
	assert(tap("수리 수습 시작 · 행동력 2점"))
	assert(not state.prepare("repair"))
	assert(tap("지윤과 첫 의뢰 받기 · 행동력 2점"))
	assert(state.energy == 0 and state.deposit == 20 and state.shared_order)
	assert(tap("내 방으로 가기"))
	assert(tap("올해의 기록 남기기"))
	assert(tap("19세 시작"))
	assert(tap("내 방으로 가기"))
	assert(not state.reveal())
	var shared_history: Array = state.history.duplicate(true)
	var shared_hand: Array = state.hand.duplicate()
	var outcomes: Array[Dictionary] = []
	var events: Array[String] = []
	for recipient in ["owner","jiyun"]:
		assert(state.age == 19 and state.history == shared_history and state.hand == shared_hand)
		assert(state.repair_practice and state.shared_order and state.deposit == 20)
		assert(tap("집주인에게 맡기기 · 나는 방에 남는다" if recipient == "owner" else "지윤에게 건네기 · 나는 방을 떠난다"))
		assert(tap("올해의 기록 남기기"))
		assert(tap("20세 시작"))
		assert(tap("내 방으로 가기"))
		assert(tap("수리 일당 40만 원 모으기 · 행동력 2점" if recipient == "owner" else "지윤과 의뢰 마무리 · 행동력 2점"))
		assert(tap("21세 시작"))
		assert(tap("내 방에서 신탁 보기"))
		assert(tap("나는 어디에서 살게 될까?"))
		assert(state.prior_reading().age == 11)
		assert(not has_label(state.DOOR_EVENT))
		assert(tap("이번 신탁 읽기"))
		assert(not state.advance_year())
		assert(not has_label(state.DOOR_EVENT))
		assert(tap("마지막 상자 들기"))
		assert(has_label(state.DOOR_EVENT))
		events.append(state.DOOR_EVENT)
		outcomes.append(state.door_outcome())
		if recipient == "owner":
			assert(tap("19세 열쇠 선택 다시 하기"))
	assert(events[0] == events[1])
	assert(outcomes[0].place == "내 이름으로 계약한 새 방" and outcomes[0].companion == "가게 주인")
	assert(outcomes[1].place == "지윤과 꾸린 작업실의 딸린 방" and outcomes[1].companion == "지윤")
	assert(state.endings == ["owner","jiyun"])
	assert(state.catalog_counts.both_homes == 1 and state.catalog_counts.repair == 1)
	assert(state.catalog_counts.reading == 3 and state.catalog_counts.stories == 4)
	assert(tap("22세로 가기"))
	for age in range(22,31):
		assert(tap("%s세로 가기" % (age+1)))
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("나는 어디에서 살게 될까?"))
	assert(tap("이번 신탁 읽기"))
	assert(state.age==31 and state.resolved and not has_label(state.LATER_EVENT))
	assert(tap("동네 기록관에 가기"))
	assert(has_label(state.LATER_EVENT))
	var oracle_count := 0
	for row: Dictionary in state.history:
		if row.has("topic"):
			assert(row.cards.size() == 3 and not row.has("success"))
			oracle_count += 1
	assert(oracle_count == 4)
	assert(tap("새 생애 시작"))
	assert(state.age == 0 and state.coat_unlocked and state.comparison.is_empty())
	assert(state.catalog_counts.exhibit == 1 and state.display_relic == 0)

	print("Godot smoke passed: ages 0-31, four oracles, distinct childhood portraits, and both routes from one age-19 checkpoint")
	quit(0)

func has_label(caption: String) -> bool:
	for node in screen.find_children("*","Label",true,false):
		if node.text == caption and node.is_visible_in_tree():
			return true
	return false

func tap(caption: String) -> bool:
	var button := find_button(caption)
	if button == null or button.disabled:
		push_error("Cannot press: " + caption)
		quit(1)
		return false
	button.pressed.emit()
	return true

func find_button(caption: String) -> Button:
	for node in screen.find_children("*","Button",true,false):
		if node.text == caption and node.is_visible_in_tree():
			return node
	return null
