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
	state.new_life()
	screen._render()
	assert(find_button("지윤에게 말 걸기") != null)
	assert(tap("자료관"))
	assert(tap("계약서 대조하기 · 행동력 1점"))
	assert(state.researched and state.energy == 2)
	assert(tap("학교"))
	assert(tap("지윤에게 말 걸기"))
	assert(screen.dialogue.visible and screen.dialogue.speaker_label.text == "지윤")
	for i in range(4):
		assert(tap("계속"))
	assert(not screen.dialogue.visible)
	assert(tap("편지 받기 · 행동력 1점"))
	assert(state.inventory.get_quantity("folded_letter") == 1 and state.energy == 1)
	assert(tap("내 방에서 신탁 보기"))
	state.roll = 0.8
	assert(tap("신탁을 펼친다"))
	assert(state.resolved and state.success)
	assert(not state.reveal())

	assert(tap("다른 선택으로 다시 시작"))
	assert(state.energy == 3 and state.inventory.get_quantity("folded_letter") == 0)
	assert(tap("내 방"))
	assert(not state.reveal())
	assert(tap("학교"))
	assert(tap("지윤에게 말 걸기"))
	for i in range(4):
		assert(tap("계속"))
	assert(tap("함께 방 찾기 · 행동력 2점"))
	assert(state.energy == 1 and state.inventory.get_quantity("folded_letter") == 0)
	assert(tap("내 방에서 신탁 보기"))
	state.roll = 0.8
	assert(tap("신탁을 펼친다"))
	assert(state.resolved and not state.success)

	print("Godot smoke passed: dialogue, both choices, inventory, location changes, oracle results, restart")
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
