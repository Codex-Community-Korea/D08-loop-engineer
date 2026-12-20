extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var life := root.get_node("DayState")
	life.new_life()
	life.age = 17
	assert(change_scene_to_file("res://scenes/pixel_yard.tscn")==OK)
	await scene_changed
	var yard := current_scene
	var player := yard.get_node("Player") as PBTopDownPlayer
	assert(player!=null and player.sprite.sprite_frames.has_animation("walk_up"))
	var start := player.position
	Input.action_press("ui_up")
	for i in range(10):
		await physics_frame
	Input.action_release("ui_up")
	assert(player.position.y < start.y)
	player.position = Vector2(286,288)
	await scene_changed
	assert(current_scene.scene_file_path.ends_with("pixel_classroom.tscn"))
	var inside := current_scene
	var npc: Node2D = inside.friend_point
	var inside_player: PBTopDownPlayer = inside.player
	inside_player.position = npc.position + Vector2(12,0)
	inside_player._try_interact()
	await scene_changed
	await process_frame
	assert(current_scene.scene_file_path.ends_with("tarot_day.tscn"))
	assert(current_scene.dialogue.visible)
	assert(life.place=="school" and life.age==17)
	assert(change_scene_to_file("res://scenes/neighborhood.tscn") == OK)
	await scene_changed
	var neighborhood := current_scene
	var status: PanelContainer = neighborhood._life_status
	assert(status.size.y >= 60 and status.position.y + status.size.y < neighborhood._stamp.position.y)
	var gym_marker: Button = neighborhood._markers["gym"]
	assert(gym_marker.accessibility_name == "운동장")
	var close_sites: Array = ["gym","gear","bank"]
	for index in range(close_sites.size()-1):
		var first: Rect2 = neighborhood._marker_rect(close_sites[index],0.42,66.0)
		var next: Rect2 = neighborhood._marker_rect(close_sites[index+1],0.42,66.0)
		assert(not first.intersects(next))
	gym_marker.pressed.emit()
	await scene_changed
	assert(life.place == "gym" and current_scene != neighborhood)
	assert(change_scene_to_file("res://scenes/neighborhood.tscn") == OK)
	await scene_changed
	var study: Button = current_scene._actions.get_node("study")
	assert(study.text.contains("행동력 1"))
	study.pressed.emit()
	await scene_changed
	assert(life.place == "school" and current_scene._plan == "study")
	assert(_tap("공부하기"))
	assert(life.energy == 2 and "study" in life.annual_done)
	assert(current_scene._activity_result.contains("행동력 −1"))
	assert(not _tap("공부하기"))
	assert(_tap("동네로 돌아가기"))
	await scene_changed
	assert(current_scene._actions.get_node("study").text.contains("올해 완료"))
	current_scene._close_year.pressed.emit()
	await scene_changed
	assert(current_scene._plan == "review" and life.age == 17)
	assert(not _tap("18세 시작") and _tap("학교로 가기"))
	assert(life.place == "school" and life.choice == "")
	life.new_life()
	life.age = 23
	assert(change_scene_to_file("res://scenes/neighborhood.tscn") == OK)
	await scene_changed
	current_scene._actions.get_node("work").pressed.emit()
	await scene_changed
	assert(_tap("아르바이트"))
	assert(life.cash == life.hourly_wage()*life.work_hours() and life.energy == 1)
	assert(current_scene._activity_result.contains(life.format_won(life.cash)))
	assert(_tap("동네로 돌아가기"))
	await scene_changed
	assert(not current_scene._actions.has_node("investment"))
	assert(current_scene._markers.has("tarot"))
	current_scene._markers["tarot"].pressed.emit()
	await scene_changed
	assert(life.place == "tarot" and not _tap("신탁 보기"))
	assert(_tap("동네 지도"))
	await scene_changed
	current_scene._markers["bank"].pressed.emit()
	await scene_changed
	assert(life.place == "bank")
	assert(not current_scene._investment_detail.visible)
	assert(_tap("상세보기"))
	assert(current_scene._investment_detail.visible and current_scene._investment_detail.dialog_text.contains("%"))
	current_scene._investment_detail.hide()
	life.investment_roll = 0.0
	var prior_cash: int = life.cash
	assert(_tap("20%"))
	assert(life.cash > prior_cash and life.energy == 0)
	assert(current_scene._activity_result.contains("현금 +"))
	assert(_tap("동네로 돌아가기"))
	await scene_changed
	current_scene._close_year.pressed.emit()
	await scene_changed
	assert(_tap("24세로 가기") and life.age == 24 and life.energy == life.capacity)
	life.cash = 2000000
	assert(change_scene_to_file("res://scenes/neighborhood.tscn") == OK)
	await scene_changed
	current_scene._markers["room"].pressed.emit()
	await scene_changed
	assert(_tap("주거 · 이사 알아보기") and _tap("원룸"))
	assert(life.housing == "studio" and life.cash == 1500000 and life.energy == life.capacity-1)
	life.age = 41
	assert(change_scene_to_file("res://scenes/neighborhood.tscn") == OK)
	await scene_changed
	assert(current_scene.decade == 2030)
	current_scene._markers["tarot"].pressed.emit()
	await scene_changed
	assert(life.place == "tarot" and _tap("신탁 보기") and _tap("인연운"))
	await create_timer(0.9).timeout
	for card_index in [21,1,12]:
		var button: Button = current_scene.find_child("Card%d" % card_index,true,false)
		assert(button != null and not button.disabled)
		var fan: Control = button.get_parent()
		button.pressed.emit()
		while is_instance_valid(fan) and fan.is_inside_tree() and fan._playing:
			await process_frame
	assert(life.oracle_picks == [21,1,12])
	assert(_tap("이번 신탁 읽기"))
	assert(life.note.contains("거처") and life.forecast_window() == "다음 해 상반기")
	assert(life.advance_year() and life.age == 42)
	assert(life.cash == 720000 and life.housing == "studio")
	life.select_location("room")
	assert(life.awaiting_relocation_choice() and not life.finish_prologue())
	var before_relocation: Dictionary = life._snapshot().duplicate(true)
	assert(life.decline_relocation() and life.housing == "studio" and not life.accept_late_opportunity())
	assert(life.relocation_outcome().before == life.relocation_outcome().after)
	life._restore_state(before_relocation)
	assert(life.accept_late_opportunity() and life.housing == "support" and life.cash == 1220000)
	assert(life.relocation_outcome().before == "원룸" and life.relocation_outcome().after == "공공 임대방")
	assert(not life.accept_late_opportunity())
	print("Pixel map smoke passed: separated map taps, bank, relocation, and tarot-house schedule")
	quit(0)

func _tap(caption: String) -> bool:
	for node in current_scene.find_children("*","Button",true,false):
		var button := node as Button
		if button.is_visible_in_tree() and not button.disabled and button.text.begins_with(caption):
			button.pressed.emit()
			return true
	return false
