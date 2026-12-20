extends Control

const PAPERCOLOR := Color("#f2efe7")
const PAPER := Color("#fdfbf5")
const INK := Color("#252b25")
const MUTED := Color("#555b50")
const PINE := Color("#264d40")
const LINE := Color("#d8d9cf")
const SELECTED := Color("#dce8dd")
const JIYUN := preload("res://assets/jiyun.png")
const MAP_ART := preload("res://assets/neighborhood.webp")
const ROOM_ART := preload("res://assets/room.webp")
const PROTAGONIST := preload("res://assets/protagonist.webp")
const MUSIC := preload("res://assets/room-theme.ogg")

var section: VBoxContainer
var music: AudioStreamPlayer
var music_button: Button
var overlay: ColorRect
var dialogue: PBDialogueBox
var spoke_to_jiyun := false

func _ready() -> void:
	theme = _day_theme()
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_min_size(Vector2i(360, 560))
	var background := ColorRect.new()
	background.color = PAPERCOLOR
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","top","right","bottom"]:
		margin.add_theme_constant_override("margin_" + side,16)
	add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	section = VBoxContainer.new()
	section.size_flags_horizontal = SIZE_EXPAND_FILL
	section.add_theme_constant_override("separation",12)
	scroll.add_child(section)

	music = AudioStreamPlayer.new()
	var recording := MUSIC.duplicate() as AudioStreamOggVorbis
	recording.loop = true
	music.stream = recording
	music.volume_db = -18
	add_child(music)
	_render()
	_build_dialogue()

func _day_theme() -> Theme:
	var custom := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Malgun Gothic","Noto Sans CJK KR","Noto Sans KR","Arial"])
	custom.default_font = font
	custom.default_font_size = 16
	custom.set_color("font_color", "Label", INK)
	custom.set_color("default_color", "RichTextLabel", INK)
	custom.set_color("font_color", "Button", INK)
	custom.set_color("font_hover_color", "Button", INK)
	custom.set_color("font_pressed_color", "Button", PINE)
	custom.set_color("font_disabled_color", "Button", MUTED)
	custom.set_stylebox("normal","Button",_box(PAPER,LINE,10))
	custom.set_stylebox("hover","Button",_box(SELECTED,PINE,10))
	custom.set_stylebox("pressed","Button",_box(SELECTED,PINE,10))
	custom.set_stylebox("disabled","Button",_box(Color("#eae8e1"),LINE,10))
	custom.set_stylebox("focus","Button",_box(Color(0,0,0,0),PINE,10,2))
	return custom

func _box(fill: Color, edge: Color, radius: int, width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	return style

func _label(content: String, size: int = 16, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(caption: String, callback: Callable, prominent := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	if prominent:
		button.add_theme_stylebox_override("normal",_box(PINE,PINE,10))
		button.add_theme_stylebox_override("hover",_box(Color("#376653"),PINE,10))
		button.add_theme_color_override("font_color",PAPER)
		button.add_theme_color_override("font_hover_color",PAPER)
	return button

func _stat_row() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := _box(PAPER,LINE,12)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		style.set_content_margin(side,8)
	panel.add_theme_stylebox_override("panel",style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	panel.add_child(row)
	var stats := [
		["나이","17세"],
		["행동력","%s/3" % DayState.energy],
		["관찰",str(int(DayState.choice == "letter") + int(DayState.researched))],
		["절제",str(int(DayState.choice == "promise"))]
	]
	for stat in stats:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",0)
		var label := _label(stat[0],13,MUTED)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var amount := _label(stat[1],19,PINE)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)
		column.add_child(amount)
		row.add_child(column)
	return panel

func _life_scene() -> Control:
	var frame := Control.new()
	frame.custom_minimum_size.y = 224
	frame.clip_contents = true
	var backdrop := TextureRect.new()
	backdrop.texture = ROOM_ART if DayState.place == "room" else MAP_ART
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	frame.add_child(backdrop)
	var portrait := TextureRect.new()
	portrait.texture = PROTAGONIST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.anchor_left = 0.27
	portrait.anchor_right = 0.73
	portrait.anchor_bottom = 1
	portrait.offset_top = 8
	portrait.offset_bottom = 24
	frame.add_child(portrait)
	return frame

func _render() -> void:
	for node in section.get_children():
		section.remove_child(node)
		node.queue_free()

	var heading := HBoxContainer.new()
	var title := _label("타로 인생기",28)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(title)
	music_button = _button("음악 끄기" if music.playing else "음악 켜기",_toggle_music)
	music_button.size_flags_horizontal = SIZE_SHRINK_END
	heading.add_child(music_button)
	section.add_child(heading)

	section.add_child(_stat_row())
	section.add_child(_life_scene())
	section.add_child(_label("오늘 갈 곳",15,MUTED))

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",8)
	for destination in [["school","학교"],["archive","자료관"],["room","내 방"]]:
		var id := str(destination[0])
		var tab := _button(str(destination[1]),_select_location.bind(id))
		tab.toggle_mode = true
		tab.set_pressed_no_signal(DayState.place == id)
		tabs.add_child(tab)
	section.add_child(tabs)

	var panel := PanelContainer.new()
	var surface := _box(PAPER,LINE,14)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		surface.set_content_margin(side,16)
	panel.add_theme_stylebox_override("panel",surface)
	section.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	panel.add_child(content)
	match DayState.place:
		"school": _school(content)
		"archive": _archive(content)
		_: _room(content)

func _school(content: VBoxContainer) -> void:
	content.add_child(_label("방과 후 교실",23))
	content.add_child(_label("지윤이 책상 옆에서 너를 기다린다. 내일 방을 비워야 한다고 한다.",16,MUTED))
	if DayState.choice != "":
		content.add_child(_label("지윤의 편지를 받았다." if DayState.choice == "letter" else "지윤을 함께 돕기로 약속했다.",17,PINE))
		content.add_child(_button("자료관으로",_select_location.bind("archive")))
		content.add_child(_button("내 방에서 신탁 보기",_select_location.bind("room"),true))
		return

	if not spoke_to_jiyun:
		content.add_child(_button("지윤에게 말 걸기",_open_jiyun,true))
		return
	var letter := _button("편지 받기 · 행동력 1점",_choose.bind("letter"))
	letter.disabled = DayState.energy < 1
	content.add_child(letter)
	var promise := _button("함께 방 찾기 · 행동력 2점",_choose.bind("promise"))
	promise.disabled = DayState.energy < 2
	content.add_child(promise)

func _archive(content: VBoxContainer) -> void:
	content.add_child(_label("동네 자료관",23))
	if DayState.researched:
		content.add_child(_label("계약서에서 푸른 문 옆 작은 방이 하루 더 비어 있다는 단서를 찾았다.",16,PINE))
	else:
		content.add_child(_label("옛 임대 계약서를 찾아 방의 주소와 퇴거 날짜를 확인할 수 있다.",16,MUTED))
	var search := _button("계약서 대조하기 · 행동력 1점",_research,true)
	search.disabled = DayState.researched or DayState.resolved or DayState.energy < 1
	content.add_child(search)
	content.add_child(_button("내 방으로",_select_location.bind("room")))

func _room(content: VBoxContainer) -> void:
	content.add_child(_label("푸른 문 앞에서",23))
	if DayState.choice == "":
		content.add_child(_label("오늘의 신탁에는 지윤과 나눈 이야기가 필요하다.",16,MUTED))
		content.add_child(_button("학교에서 지윤 만나기",_select_location.bind("school"),true))
		return
	if not DayState.resolved:
		var hint := "종이 위에 불빛이 오래 남는다." if DayState.researched else "문틈이 어둡다. 바깥이 잘 보이지 않는다."
		content.add_child(_label(hint,16,MUTED))
		content.add_child(_button("신탁을 펼친다",_reveal,true))
		return
	if DayState.success and DayState.choice == "letter" and DayState.researched:
		content.add_child(_label("편지의 주소와 계약서가 일치한다. 지윤에게 하루 더 머물 방을 찾아 줬다.",17))
	elif DayState.success:
		content.add_child(_label("지윤에게 잠시 머물 곳을 구했다. 해가 지기 전 함께 짐을 옮긴다.",17))
	else:
		content.add_child(_label("오늘은 방을 구하지 못했다. 지윤과 내일 함께 문을 두드리기로 했다.",17))
	content.add_child(_button("다른 선택으로 다시 시작",_restart,true))

func _select_location(location: String) -> void:
	DayState.select_location(location)
	_render()

func _toggle_music() -> void:
	if music.playing:
		music.stop()
	else:
		music.play()
	music_button.text = "음악 끄기" if music.playing else "음악 켜기"

func _choose(action: String) -> void:
	if DayState.choose(action):
		_render()

func _research() -> void:
	if DayState.look_up_contract():
		_render()

func _reveal() -> void:
	if DayState.reveal():
		_render()

func _restart() -> void:
	spoke_to_jiyun = false
	DayState.new_life()
	_render()

func _open_jiyun() -> void:
	overlay.show()
	dialogue.open_dialogue("지윤",[
		"있잖아. 집주인이 내일까지 방을 비우래.",
		"주소를 적어 왔어. 잠깐 같이 찾아봐 줄래?"
	],JIYUN)
	dialogue.get_node("Panel/Next").grab_focus()

func _build_dialogue() -> void:
	overlay = ColorRect.new()
	overlay.color = Color(0.13,0.17,0.13,0.56)
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	overlay.hide()
	add_child(overlay)
	dialogue = PBDialogueBox.new()
	dialogue.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	dialogue.offset_top = -220
	dialogue.offset_left = 16
	dialogue.offset_right = -16
	dialogue.offset_bottom = -16
	overlay.add_child(dialogue)
	var panel := Panel.new()
	panel.name = "Panel"
	panel.add_theme_stylebox_override("panel",_box(PAPER,LINE,14))
	panel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dialogue.add_child(panel)

	var portrait := TextureRect.new()
	portrait.name = "PortraitRect"
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2(14,12)
	portrait.size = Vector2(52,52)
	panel.add_child(portrait)
	var speaker := _label("",20,PINE)
	speaker.name = "SpeakerLabel"
	speaker.position = Vector2(76,16)
	speaker.size = Vector2(120,30)
	panel.add_child(speaker)
	var body := RichTextLabel.new()
	body.name = "BodyLabel"
	body.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	body.offset_left = 76
	body.offset_right = -16
	body.offset_top = 52
	body.offset_bottom = -60
	body.scroll_active = false
	panel.add_child(body)
	var next := _button("계속",dialogue.advance_line,true)
	next.name = "Next"
	panel.add_child(next)
	next.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	next.offset_top = -52
	next.offset_left = 12
	next.offset_right = -12
	next.offset_bottom = -8

	# Resolve the starter dialogue nodes after adding the programmatic panel.
	dialogue.speaker_label = speaker
	dialogue.body_label = body
	dialogue.portrait_rect = portrait
	dialogue.dialogue_finished.connect(func() -> void:
		overlay.hide()
		spoke_to_jiyun = true
		_render()
	)
