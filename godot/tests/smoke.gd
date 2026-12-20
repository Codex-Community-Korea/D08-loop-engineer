extends SceneTree

const Catalog := preload("res://scripts/collection_catalog.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")
const LifeDialogue := preload("res://scripts/life_dialogue.gd")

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
	var life_status: PanelContainer = screen._life_status
	assert(life_status.get_parent() == screen.scroll.get_parent() and life_status.get_index() < screen.scroll.get_index())
	var summary := life_status.find_child("Summary",true,false)
	var stats := life_status.find_child("Stats",true,false)
	assert(summary.get_index() < stats.get_index())
	assert(summary.get_child_count() == 4 and stats.get_child_count() == 4)
	for index in range(4):
		assert(summary.get_child(index).get_child(0).text == ["나이","순자산","행동력","스트레스"][index])
	var targets := [state.INVESTMENT_STUDY_CAP,state.TRAINING_FOR_CAPACITY,state.REEMPLOYMENT_NETWORK_GOAL,state.NETWORK_STYLE_BONUS_CAP]
	for index in range(4):
		var column := stats.get_child(index)
		assert(column.get_child(0).get_child(0).text == ["지능","체력","인연","자기관리"][index])
		assert(column.get_child(1).max_value == targets[index])
	assert(screen._scene_title()=="0세의 신탁")
	assert(has_label("태어난 날의 신탁") and find_button("변화운") != null)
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
	for arcana in range(-1,22):
		var art: AtlasTexture = OracleCard.artwork(arcana)
		assert(art.get_image().get_size() == OracleCard.CARD_SIZE and not deck_regions.has(art.region))
		deck_regions[art.region] = true
	screen._select_location("gear")
	assert(find_button("업적") != null)
	assert(not state.toggle_relic(0))
	screen._select_location("school")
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
	screen._select_location("tarot")
	assert(not state.catalog_counts.is_empty())
	assert(tap("변화운"))
	_pick_three()
	var initial_hand: Array[int]=state.hand.duplicate()
	screen._inspect_card(0)
	assert(screen.card_dialog.visible and screen.card_dialog.title.ends_with(state.ARCANA[initial_hand[0]]))
	screen.card_dialog.hide()
	assert(tap("이번 신탁 읽기"))
	var first: Dictionary=state.history.back()
	assert(first.age==0 and first.cards.size()==3 and not first.note.is_empty())
	assert(first.dorm_support == state.opening_card_support() and first.dorm_support >= 50000)
	assert(tap("2세 · 돌봄 선택") and not state.is_oracle_age())
	assert(state.toggle_relic(0) and state.equipped_relics.accessory == 0)
	assert(screen._footer_content.get_child_count() == 1)
	assert(screen._footer_content.get_child(0).text == "3세로 가기")
	var first_life: String = state.life_id
	assert(tap("설정"))
	assert(find_button("1번 생애 · 2세 · 플레이 중") != null)
	assert(tap("2번 생애 · 새 생애"))
	assert(state.active_slot == 1 and state.age == 0 and state.life_id != first_life)
	assert(state.catalog_counts.get("reading",0) == 0 and state.equipped_relics.is_empty())
	assert(tap("인연운"))
	_pick_three()
	assert(tap("이번 신탁 읽기"))
	assert(tap("2세 · 돌봄 선택"))
	assert(tap("설정"))
	assert(tap("10번 생애 · 새 생애"))
	assert(state.age == 0 and state.active_slot == 9)
	assert(tap("설정"))
	assert(tap("1번 생애 · 2세 이어하기"))
	assert(state.active_slot == 0 and state.age == 2 and state.life_id == first_life)
	assert(state.catalog_counts.reading == 1 and state.equipped_relics.accessory == 0)
	assert(state.slot_summary(1).age == 2)
	assert(find_button("본인 사진 사용하기") == null)
	for age in range(2,11):
		assert(state.age==age)
		if age == 2:
			assert(find_button("3세로 가기").disabled)
			assert(not state.choose_childhood_support("growth"))
			assert(tap("동네 놀이모임에 보내기\n신탁 · 5세 · 체력과 운동 누적 +2"))
		if age == 5:
			assert(state.training_total == 2 and state.training_progress == 2)
		if age == 8:
			assert(has_label("1998년 · 외환위기 이후"))
			assert(tap("부모님과 장보기 목록 적기"))
			assert(state.crisis_habit == "budget" and not state.choose_crisis_memory("library"))
		assert(tap("%s세로 가기" % (age+1)))
	_open_oracle_house()
	assert(tap("변화운"))
	_pick_three()
	assert(state.prior_reading().age==0)
	assert(tap("이번 신탁 읽기"))
	assert(first.note.contains("창밖 풍경") and state.note.contains("마지막 상자"))
	assert(not state.note.contains("철거") and not state.note.contains("10월"))
	assert(tap("12세로 가기"))
	for age in range(12,17):
		if age == 16:
			screen._select_location("gym")
			assert(tap("운동하기 · 행동력 1점"))
			assert(tap("운동하기 · 행동력 1점"))
			assert(not state.train())
			screen._select_location("school")
		assert(tap("%s세로 가기" % (age+1)))

	assert(state.capacity == 4)
	screen._select_location("gym")
	assert(tap("운동하기 · 행동력 1점"))
	screen._select_location("school")
	assert(tap("지윤에게 말 걸기"))
	for i in range(4):
		assert(tap("계속"))
	assert(tap("상담 메모 받기 · 행동력 1점"))
	assert(state.inventory.get_quantity("folded_letter")==1)
	assert(tap("내 방으로 가기"))
	state.roll = 0.8
	assert(tap("올해의 기록 남기기"))
	assert(not state.success)
	assert(tap("18세 시작"))
	assert(state.capacity == 4 and state.training_total == 5)
	assert(tap("현장실습 신청 · 행동력 2점"))
	assert(not state.prepare("repair"))
	assert(tap("전공·장학금 알아보기 · 행동력 2점"))
	assert(state.energy == 0 and state.deposit == 30 and state.shared_order)
	assert(tap("내 방으로 가기"))
	assert(tap("올해의 기록 남기기"))
	assert(tap("19세 시작"))
	assert(tap("내 방으로 가기"))
	assert(not state.reveal())
	var checkpoint: Dictionary = state._snapshot().duplicate(true)
	var shared_history: Array = state.history.duplicate(true)
	var shared_hand: Array = state.hand.duplicate()
	var outcomes: Array[Dictionary] = []
	var events: Array[String] = []
	for recipient in ["owner","jiyun"]:
		assert(state.age == 19 and state.history == shared_history and state.hand == shared_hand)
		assert(state.repair_practice and state.shared_order and state.deposit == 30)
		assert(tap("회사 취업 준비" if recipient == "owner" else "대학 진학 준비"))
		assert(tap("올해의 기록 남기기"))
		assert(tap("20세 시작"))
		assert(tap("내 방으로 가기"))
		assert(tap("회사 면접 보기 · 행동력 2점" if recipient == "owner" else "대학 등록하기 · 행동력 2점"))
		assert(tap("21세 시작"))
		_open_oracle_house()
		assert(tap("변화운"))
		_pick_three()
		assert(state.prior_reading().age == 11)
		assert(not has_label(state.DOOR_EVENT))
		assert(tap("이번 신탁 읽기"))
		assert(not state.advance_year())
		assert(not has_label(state.DOOR_EVENT))
		assert(tap("마지막 상자 들기"))
		assert(has_label(state.DOOR_EVENT))
		events.append(state.DOOR_EVENT)
		outcomes.append(state.door_outcome())
		assert(find_button("19세 진로 선택 다시 하기") == null)
		if recipient == "owner":
			state._restore_state(checkpoint)
			screen._render()
	assert(events[0] == events[1])
	assert(outcomes[0].place == "회사 기숙사" and outcomes[0].companion == "회사 동료")
	assert(outcomes[1].place == "대학교 기숙사" and outcomes[1].companion == "지윤")
	assert(state.endings == ["jiyun"])
	assert(state.catalog_counts.both_homes == 1 and state.catalog_counts.repair == 1)
	assert(state.catalog_counts.reading == 3 and state.catalog_counts.stories == 4)
	assert(tap("22세로 가기"))
	for age in range(22,31):
		assert(tap("%s세로 가기" % (age+1)))
	_open_oracle_house()
	assert(tap("변화운"))
	_pick_three()
	assert(tap("이번 신탁 읽기"))
	assert(state.age==31 and state.resolved and not has_label(state.LATER_EVENT))
	assert(tap("도서관 멘토링에 가기"))
	assert(has_label(state.LATER_EVENT))
	var oracle_count := 0
	for row: Dictionary in state.history:
		if row.has("topic"):
			assert(row.cards.size() == 3 and not row.has("success"))
			oracle_count += 1
	assert(oracle_count == 4)
	assert(tap("새 생애 시작"))
	assert(state.age == 0 and state.coat_unlocked)
	assert(state.ARCANA.size() == 22)
	state._restore_hand([22,7,23])
	assert(state.hand[1] == 7 and state.hand.min() >= 0 and state.hand.max() < 22)
	assert(state.hand[0] != state.hand[2])
	assert(state.catalog_counts.exhibit == 1 and state.equipped_relics.accessory == 0)
	assert(state.ranking("age")[0].slot == 2)
	assert(tap("랭킹"))
	assert(screen.rank_dialog.visible)
	screen.rank_dialog.hide()

	state.age = 20
	screen._select_location("school")
	var previous_cash: int = state.cash
	assert(state.hourly_wage() == 4110)
	assert(state.do_annual("study"))
	assert(is_equal_approx(state.investment_probability(),0.45))
	assert(state.do_annual("work") and not state.do_annual("work"))
	assert(state.cash-previous_cash == 4110*80 and state.ledger.back().gross == 4110*80)
	state.energy = 3
	state.select_location("bank")
	state.investment_roll = 0.1
	var before: int = state.cash
	var stake: int = state.investment_stake(50)
	assert(state.invest(50) and not state.invest(50))
	assert(state.cash == before+roundi(stake*0.30) and state.ledger.back().stake == stake)
	var frozen: Dictionary = state._snapshot().duplicate(true)
	state._restore_state(frozen)
	assert(is_equal_approx(state.investment_roll,0.1) and not state.can_invest())
	state.age = 25
	state.fate_end_age = 26
	state.resolved = true
	assert(state.advance_year() and state.life_ended and not state.advance_year())

	state.new_life()
	state.age = 40
	state.cash = 20000000
	state.annual_counts = {"work":10,"service":16}
	state.select_location("school")
	assert(state.expand_business() and state.business_level == 1)
	assert(state.cash == 8000000 and not state.operate_business())
	state.annual_done.clear()
	state.energy = 3
	state.business_roll = 0.99
	state.cash = 10
	assert(state.operate_business() and state.business_level == 0 and state.cash == 0)
	state.select_location("journal")
	state.public_role = 2
	state.energy = 3
	state.last_election_age = 36
	state.public_roll = 0.1
	assert(state.run_for_office() and state.public_role == 3)

	state.new_life()
	state.age = 25
	state.cash = 400000
	state.annual_counts = {"work":2}
	state.stress = 95
	assert(state.choose_year_goal("work") and not state.choose_year_goal("study"))
	state.select_location("school")
	assert(state.do_annual("work") and state.year_goal_met())
	var work_income: int = state.operating_result()
	state.select_location("bank")
	var before_bank: int = state.net_assets()
	assert(state.banking("borrow") and state.debt == 450000 and not state.banking("borrow"))
	assert(state.banking("deposit") and state.savings > 0)
	assert(state.operating_result() == work_income and state.net_assets() == before_bank)
	state.select_location("room")
	var before_rest: int = state.energy
	assert(state.do_annual("rest") and state.energy == before_rest and state.stress == 80)
	assert(not state.do_annual("rest"))
	var obligations: Dictionary = state._snapshot().duplicate(true)
	state._restore_state(obligations)
	assert(state.year_goal == "work" and state.stress == 80 and state.debt == 450000)
	var previous_balance: int = state.cash
	var previous_savings: int = state.savings
	assert(state.finish_prologue())
	assert(state.goals_met == 1 and state.year_goal == "" and state.stress == 62)
	assert(state.energy == state.capacity and state.cash == previous_balance-27000)
	assert(state.savings == previous_savings + previous_savings/50 and state.debt == 450000)
	state.select_location("bank")
	assert(state.banking("repay") and state.debt == 0)
	state.stress = 100
	assert(state.finish_prologue() and state.energy == state.capacity-1)

	state.new_life()
	state.age = 19
	var original_energy: int = state.energy
	var first_lines := LifeDialogue.jiyun_lines(19,"",false)
	var follow_up := LifeDialogue.jiyun_lines(19,"",false,true)
	assert(not state.has_conversation("지윤",""))
	state.log_conversation("지윤","",first_lines)
	assert(state.has_conversation("지윤","") and first_lines != follow_up)
	state.log_conversation("지윤","",follow_up)
	state.log_conversation("지윤","",follow_up)
	assert(state.recent_conversations.size() == 2 and state.energy == original_energy and state.route == "")
	assert(LifeDialogue.jiyun_lines(19,"owner",false) != LifeDialogue.jiyun_lines(19,"jiyun",false))
	assert(LifeDialogue.memory_for_age(6,10) != LifeDialogue.memory_for_age(7,10))
	var conversation_save: Dictionary = state._snapshot().duplicate(true)
	state._restore_state(conversation_save)
	assert(state.has_conversation("지윤",""))

	state.new_life()
	state.select_location("tarot")
	assert(state.select_topic("bonds"))
	var old_save: Dictionary = state._snapshot().duplicate(true)
	old_save.erase("birth_oracle")
	old_save.age = 1
	var first_five: Array = old_save.oracle_fan.slice(0,5)
	old_save.oracle_fan = first_five
	old_save.oracle_picks = [3]
	old_save.place = "room"
	state._restore_state(old_save)
	assert(state.place == "tarot")
	assert(state.oracle_fan.size() == 22 and state.oracle_fan.slice(0,5) == first_five)
	assert(state.oracle_picks == [3] and state.pick_oracle_card(21))

	_start_fate_preparation("growth",{"study":1})
	assert(state.forecast_window().begins_with("18세") and not state.fate_ready("growth"))
	state.age = 12
	state.resolved = false
	state.select_location("school")
	assert(state.do_annual("study") and state.fate_ready("growth") == (state.fate_goal() == 1))
	assert(state.finish_prologue() and state.do_annual("study"))
	state.age = 18
	state.energy = 2
	assert(state.prepare("repair") and state.prepare("order") and state.energy == 0)

	_start_fate_preparation("bonds",{})
	state.age = 20
	state.resolved = false
	state.route = "jiyun"
	assert(not state.finish_preparation())
	state.annual_counts.friend = 2
	assert(state.finish_preparation() and state.workshop_ready and not state.shared_order)

	_start_fate_preparation("wealth",{})
	state.age = 21
	state.route = "owner"
	state.deposit = 40
	state.cash = 260000
	state.annual_counts.work = 1
	assert(not state.can_fund_dorm() and state.witness_door())
	var contribution: int = state.dorm_top_up()
	assert(state.fund_dorm() and state.cash == 260000-contribution and state.door_outcome().place == "회사 기숙사")
	assert(not state.fund_dorm())

	state.new_life()
	assert(state.select_topic("change"))
	assert(state.pick_oracle_card(state.oracle_fan.find(21)))
	for slot in range(state.oracle_fan.size()):
		if state.oracle_picks.size() == 3:
			break
		state.pick_oracle_card(slot)
	assert(state.opening_card_support() == 150000 and state.reveal_oracle())
	assert(state.advance_from_birth() and state.age == 2 and not state.resolved)
	assert(state.choose_childhood_support("change"))
	state.age = 21
	state.route = "owner"
	state.cash = 50000
	state.deposit = 40
	state.topic = "change"
	state.resolved = true
	state.select_location("room")
	assert(state.door_outcome().place == "부모님이 이사한 집")
	assert(state.witness_door())
	var birth_promise: Dictionary = state._snapshot().duplicate(true)
	state.childhood_support = "family"
	assert(not state.can_fund_dorm() and state.birth_dorm_discount() == 0)
	state._restore_state(birth_promise)
	assert(state.can_fund_dorm() and state.dorm_top_up() == 50000)
	assert(state.fund_dorm() and state.cash == 0 and state.door_outcome().place == "회사 기숙사")
	assert(state.birth_dorm_support_used() == 150000 and not state.fund_dorm())
	state._restore_state(state._snapshot().duplicate(true))
	assert(state.birth_dorm_support_used() == 150000 and state.door_outcome().place == "회사 기숙사")

	_start_fate_preparation("change",{})
	state.age = 21
	state.annual_counts.home = 2
	assert(not state.can_choose_supported_home() and state.witness_door())
	assert(state.choose_supported_home() and state.door_outcome().place == "청년 임대방")

	state.new_life()
	state.age = 11
	state.select_location("tarot")
	assert(state.select_topic("growth"))
	var magician: int = state.oracle_fan.find(1)
	assert(state.pick_oracle_card(magician))
	for i in range(state.oracle_fan.size()):
		if state.oracle_picks.size() == 3:
			break
		state.pick_oracle_card(i)
	assert(state.reveal_oracle() and state.fate_goal() == 1)
	assert(state.fate_preparation.guide == "마법사" and state.forecast_window().begins_with("18세"))

	state.new_life()
	var starting: Dictionary = state.live_ranks()
	assert(starting.age == 1086 and starting.wealth == 1086)
	assert(state.rank_season_code({"year":2026,"month":12,"day":20,"weekday":0}) == "261203")
	assert(state.rank_season_code({"year":2026,"month":12,"day":21,"weekday":1}) == "261204")
	assert(state.RANK_TITLES.keys().slice(0,4) == ["age","wealth","friend","items"])
	state.age = 12
	state.cash = 900000
	var advancing: Dictionary = state.live_ranks()
	assert(advancing.age < starting.age and advancing.wealth < starting.wealth)
	var rows: Array = state.ranking("wealth",true)
	assert(rows.size() == 1086)
	var richer := 0
	var names := {}
	var english_names := 0
	for row in rows:
		richer += int(row.score > state.cash)
		if row.has("sample"):
			assert(not names.has(row.name))
			names[row.name] = true
			english_names += int(str(row.name).contains(" "))
	assert(richer + 1 == advancing.wealth)
	assert(english_names == 542 and names.size()-english_names == 543)
	state.network_points = 20
	var social: Dictionary = state.live_ranks()
	assert(social.friend < starting.friend)
	assert(state.ranking("items",true).size() == 1086 and state.item_points({"age":12}) > 0)

	_start_fate_preparation("growth",{})
	state.age = 15
	state.resolved = false
	var checkpoint_energy: int = state.energy
	assert(state.choose_fate_checkpoint("prepare"))
	assert(state.fate_progress() == 1 and state.energy == checkpoint_energy-1)
	assert(not state.choose_fate_checkpoint("cash"))
	var saved_preparation: Dictionary = state._snapshot().duplicate(true)
	state._restore_state(saved_preparation)
	assert(state.fate_preparation.checkpoint == "prepare" and state.fate_progress() == 1)

	await process_frame
	await process_frame
	var orphans_before := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	_check_linked_chapters()
	_check_judge_demo()
	await process_frame
	await process_frame
	assert(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= orphans_before)
	print("Godot smoke passed: life links, stat naming, both routes, oracle payoff, and no added orphan nodes")
	quit(0)

func _check_linked_chapters() -> void:
	state.new_life()
	screen._render()
	assert(tap("인연운"))
	_pick_three()
	assert(tap("이번 신탁 읽기") and tap("2세 · 돌봄 선택"))
	assert(tap("같은 골목 이웃과 번갈아 돌보기\n신탁 · 5세 · 인연 +4"))
	assert(tap("3세로 가기") and tap("5세 · 돌봄이 남긴 것"))
	assert(state.age == 5 and state.network_points == 4)
	assert(tap("8세 · 외환위기 이후") and state.age == 8)
	assert(tap("부모님과 장보기 목록 적기"))
	assert(state.life_chapters().map(func(row: Dictionary) -> int: return int(row.age)) == [0,2,5,8])
	assert(tap("일기장") and has_label("남긴 장면") and has_label("돌봄이 남긴 것"))
	assert(tap("올해 장면으로 돌아가기") and has_label("1998년 · 외환위기 이후"))
	state._adjust_stress(70)
	screen._open_year_activity("room","rest")
	assert(has_label("70/100"))
	assert(tap("쉬는 날 갖기 · 스트레스 −20"))
	assert(has_label("50/100") and screen._activity_result.contains("스트레스 70 → 50"))

func _check_judge_demo() -> void:
	state.new_life()
	assert(not state.stage_judge_door())
	state.judge_demo = true
	screen._render()
	assert(tap("변화운"))
	_pick_three()
	var support: int = state.opening_card_support()
	assert(tap("이번 신탁 읽기") and tap("2세 · 돌봄 선택"))
	assert(find_button("21세 이삿날 · 시연용 체크포인트").disabled)
	assert(tap("부모님이 번갈아 돌보기\n5세 · 가족 지원금 6만 원"))
	assert(tap("21세 이삿날 · 시연용 체크포인트"))
	var first_seed: int = state.fate_seed
	var first_history: Array = state.history.duplicate(true)
	assert(state.age == 21 and state.door_outcome().place == "부모님이 이사한 집")
	assert(state.deposit == 40 and state.cash == 150000 and not state.can_fund_dorm())
	assert(tap("돌봄 다시 선택") and state.age == 2 and state.childhood_support.is_empty())
	assert(state.judge_previous_home == "부모님이 이사한 집")
	assert(tap("동네 놀이모임에 보내기\n신탁 · 5세 · 체력과 운동 누적 +2"))
	assert(tap("21세 이삿날 · 시연용 체크포인트"))
	assert(state.fate_seed == first_seed and state.history == first_history)
	assert(state.deposit == 40 and state.cash == 150000 and state.can_fund_dorm())
	assert(tap("회사 기숙사 들어가기 · 내 돈 %s" % state.format_won(200000-support)))
	assert(state.door_outcome().place == "회사 기숙사" and state.birth_dorm_support_used() == support)
	assert(tap("마지막 장 · 시연") and state.life_ended and state.age == 42)
	assert(find_button("공유 이미지 저장") != null)

func _start_fate_preparation(track: String, counts: Dictionary) -> void:
	state.new_life()
	state.age = 11
	state.annual_counts = counts
	state.select_location("tarot")
	assert(state.select_topic(track))
	_pick_three()
	assert(state.reveal_oracle())
	state.select_location("room")

func _open_oracle_house() -> void:
	screen._select_location("tarot")
	assert(tap("신탁 보기"))

func _pick_three() -> void:
	assert(state.oracle_fan.size() == 22 and not state.reveal_oracle())
	for card_id in range(22):
		assert(card_id in state.oracle_fan)
	assert(state.pick_oracle_card(2) and not state.pick_oracle_card(2))
	var mid_draw: Dictionary = state._snapshot().duplicate(true)
	state._restore_state(mid_draw)
	assert(state.oracle_fan == mid_draw.oracle_fan and state.oracle_picks == [2])
	assert(state.pick_oracle_card(0) and state.pick_oracle_card(3))
	assert(state.hand == [state.oracle_fan[2],state.oracle_fan[0],state.oracle_fan[3]])
	screen._render()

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
