extends SceneTree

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
	assert(tap("17세 이어하기"))
	assert(state.age==17 and not state.awaiting_resume_choice)
	state.awaiting_resume_choice = true
	screen._render()
	assert(tap("0세부터 시작"))

	assert(state.age==0 and find_button("본인 사진 사용하기")!=null)
	assert(screen._scene_title()=="골목 끝 단칸방")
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
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("인연운 · 가족과 친구"))
	var initial_hand: Array[int]=state.hand.duplicate()
	assert(tap("이번 신탁 읽기"))
	var first: Dictionary=state.history.back()
	assert(first.age==1 and first.cards.size()==3 and not first.note.is_empty())
	assert(tap("2세로 가기"))
	for age in range(2,11):
		assert(state.age==age)
		assert(tap("%s세로 가기" % (age+1)))
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("인연운 · 가족과 친구"))
	assert(state.prior_reading().age==1)
	for card in state.hand:
		assert(card not in initial_hand)
	assert(tap("이번 신탁 읽기"))
	assert(state.note.contains("1세"))
	assert(tap("12세로 가기"))
	for age in range(12,17):
		assert(tap("%s세로 가기" % (age+1)))

	assert(tap("운동장"))
	assert(tap("체력 단련 · 행동력 2점"))
	var starting_capacity: int = state.capacity
	for age in range(17,21):
		assert(state.age==age)
		if age==18:
			assert(state.capacity==starting_capacity+1)
		assert(tap("학교"))
		assert(tap("지윤에게 말 걸기"))
		for i in range(4):
			assert(tap("계속"))
		assert(tap("편지 받기 · 행동력 1점"))
		assert(state.inventory.get_quantity("folded_letter")==1)
		assert(tap("내 방으로 가기"))
		if age==19:
			assert(not state.reveal())
			assert(tap("지윤에게 건네기 · 나는 방을 떠난다"))
		state.roll=0.5 if age==17 else 0.8
		assert(tap("올해의 기록 남기기"))
		assert(state.resolved)
		if age==17:
			assert(state.success)
		assert(tap("%s세 시작" % (age+1)))
	assert(state.endings==["jiyun"])
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("인연운 · 관계와 연애"))
	assert(state.prior_reading().age==11)
	assert(tap("이번 신탁 읽기"))
	assert(tap("22세로 가기"))
	for age in range(22,31):
		assert(tap("%s세로 가기" % (age+1)))
	assert(tap("내 방에서 신탁 보기"))
	assert(tap("전환운 · 달라지는 길"))
	assert(tap("이번 신탁 읽기"))
	assert(state.age==31 and state.resolved)
	var oracle_count := 0
	for row: Dictionary in state.history:
		if row.has("topic"):
			oracle_count+=1
	assert(oracle_count==4)
	assert(tap("새 생애 시작"))
	assert(state.age==0 and state.coat_unlocked)

	print("Godot smoke passed: ages 0-31, 4 oracles, topic continuity, fresh cards, school scenes and ending")
	quit(0)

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
