extends Control

const PAPERCOLOR := Color("#1b1916")
const PAPER := Color("#25221e")
const INK := Color("#faf2e5")
const MUTED := Color("#c9bdad")
const TINT := Color("#ebc792")
const TINT_INK := Color("#211a11")
const LINE := Color("#554d43")
const SELECTED := Color("#383027")
const PLACE_NAMES := {"school":"학교","gym":"운동장","room":"내 방","gear":"유품함","avatar":"내 초상"}
const STORY_TITLES := {"gym":"운동장","room":"일기장","gear":"다음 생애에 가져갈 것","avatar":"나이마다 달라지는 얼굴"}
const SCHOOL_TITLES := {17:"지윤의 편지",18:"빈방 소식",19:"푸른 문의 열쇠",20:"이삿짐 속 사진"}
const SCHOOL_STORIES := {
	17:"집주인이 내일 방을 비우라고 했다며, 접은 편지를 내민다.",
	18:"지윤이 푸른 문 옆에 빈방이 생겼다는 소식을 들었다. 수업이 끝나면 함께 들러 보자고 한다.",
	19:"집주인과 지윤이 푸른 문 앞에 서 있다. 반달 흠집이 있는 열쇠는 아직 내 손에 있다.",
	20:"이삿짐 상자에서 옛 사진이 나왔다. 한 해 전 열쇠를 건네던 날이 떠오른다."
}
const CHILDHOOD_MEMORIES := {
	2:"비가 들이치면 창가에 대야를 받쳤다. 물이 떨어지는 소리를 세다가 잠들었다.",
	3:"동네 도서관에서 그림책을 빌렸다. 집에 와서는 가족에게 책장을 한 장씩 넘겨 줬다.",
	4:"냉장고 문에 붙인 봉투에는 다음 달 월세가 들어 있었다. 가족은 봉투를 닫고 네가 그린 집 그림을 그 옆에 붙였다."
}
const JIYUN := preload("res://assets/jiyun.png")
const MAP_ART := preload("res://assets/neighborhood.webp")
const ROOM_ART := preload("res://assets/room.webp")
const PROTAGONIST := preload("res://assets/protagonist.webp")
const ADULT := preload("res://assets/age-20.webp")
const COAT := preload("res://assets/coat.webp")
const MUSIC := preload("res://assets/room-theme.ogg")

var section: VBoxContainer
var dock: HBoxContainer
var scroll: ScrollContainer
var music: AudioStreamPlayer
var music_button: Button
var overlay: ColorRect
var dialogue: PBDialogueBox
var spoke_to_jiyun := false
var selected_card := -1
var photo_dialog: FileDialog
var preview_age := 0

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
		margin.add_theme_constant_override("margin_" + side,20)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",12)
	margin.add_child(layout)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	section = VBoxContainer.new()
	section.size_flags_horizontal = SIZE_EXPAND_FILL
	section.add_theme_constant_override("separation",16)
	scroll.add_child(section)
	layout.add_child(HSeparator.new())
	dock = HBoxContainer.new()
	dock.add_theme_constant_override("separation",8)
	layout.add_child(dock)

	music = AudioStreamPlayer.new()
	var recording := MUSIC.duplicate() as AudioStreamOggVorbis
	recording.loop = true
	music.stream = recording
	music.volume_db = -18
	add_child(music)
	_render()
	_build_dialogue()
	photo_dialog = FileDialog.new()
	photo_dialog.access = FileDialog.ACCESS_FILESYSTEM
	photo_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	photo_dialog.use_native_dialog = true
	photo_dialog.filters = PackedStringArray(["*.jpg, *.jpeg, *.png ; 이미지 파일"])
	add_child(photo_dialog)
	photo_dialog.file_selected.connect(GameService.select_photo)
	GameService.changed.connect(_render)
	get_window().size_changed.connect(_fit_hit_targets)
	_fit_hit_targets()
	if DayState.open_friend_on_arrival:
		DayState.open_friend_on_arrival = false
		if DayState.choice == "":
			_open_jiyun.call_deferred()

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
	custom.set_color("font_pressed_color", "Button", TINT)
	custom.set_color("font_disabled_color", "Button", MUTED)
	custom.set_stylebox("normal","Button",_box(PAPER,LINE,8))
	custom.set_stylebox("hover","Button",_box(SELECTED,LINE,8))
	custom.set_stylebox("pressed","Button",_box(SELECTED,LINE,8))
	custom.set_stylebox("disabled","Button",_box(PAPERCOLOR,LINE,8))
	custom.set_stylebox("focus","Button",_box(Color(0,0,0,0),TINT,8,2))
	var divider := StyleBoxLine.new()
	divider.color = LINE
	custom.set_stylebox("separator","HSeparator",divider)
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
	button.custom_minimum_size.y = _action_height()
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	if prominent:
		button.add_theme_stylebox_override("normal",_box(TINT,TINT,8,0))
		button.add_theme_stylebox_override("hover",_box(Color("#f5d8b0"),TINT,8,0))
		button.add_theme_stylebox_override("pressed",_box(Color("#d7ae73"),TINT,8,0))
		button.add_theme_color_override("font_color",TINT_INK)
		button.add_theme_color_override("font_hover_color",TINT_INK)
		button.add_theme_color_override("font_pressed_color",TINT_INK)
	return button

func _action_height() -> float:
	var scale_factor := maxf(0.1, minf(get_window().size.x / 540.0, get_window().size.y / 880.0))
	return maxf(48.0,ceilf(44.0 / scale_factor))

func _fit_hit_targets() -> void:
	var height := _action_height()
	for node in find_children("*","Button",true,false):
		var button := node as Button
		button.custom_minimum_size.y = height
	if dialogue != null:
		var next := dialogue.get_node("Panel/Next") as Button
		next.offset_top = -height - 8
		dialogue.body_label.offset_bottom = -height - 16

func _stat_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	var stats := [
		["행동력","%s/%s" % [DayState.energy,DayState.capacity]],
		["관찰",str(DayState.trait_total("letter"))],
		["절제",str(DayState.trait_total("promise"))]
	]
	for stat in stats:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",0)
		var label := _label(stat[0],14,MUTED)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		var amount := _label(stat[1],22,TINT if stat[0]=="행동력" else INK)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		column.add_child(label)
		column.add_child(amount)
		row.add_child(column)
	return row

func _life_scene() -> Control:
	var frame := Control.new()
	frame.custom_minimum_size.y = 232
	frame.clip_contents = true
	var backdrop := TextureRect.new()
	backdrop.texture = ROOM_ART if DayState.place == "room" else MAP_ART
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	frame.add_child(backdrop)
	var portrait := TextureRect.new()
	var age: int = preview_age if DayState.place == "avatar" else DayState.age
	var personal := GameService.portrait_for(age)
	portrait.texture = personal if personal != null else _default_portrait(age)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.anchor_left = 0.43
	portrait.anchor_right = 1.0
	portrait.anchor_bottom = 1
	portrait.offset_top = 8
	portrait.offset_bottom = 24
	frame.add_child(portrait)
	var shade := TextureRect.new()
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0,0.35,1.0])
	ramp.colors = PackedColorArray([Color("#14110fe8"),Color("#14110f80"),Color("#14110f00")])
	var gradient := GradientTexture2D.new()
	gradient.gradient = ramp
	gradient.fill_from = Vector2(0.14,1)
	gradient.fill_to = Vector2(0.74,0.18)
	shade.texture = gradient
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	frame.add_child(shade)
	var caption := VBoxContainer.new()
	caption.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	caption.offset_top = -80
	caption.offset_bottom = -16
	caption.offset_left = 16
	caption.offset_right = -16
	caption.add_theme_constant_override("separation",0)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.add_child(_label(str(PLACE_NAMES[DayState.place]),14,INK))
	var title := _scene_title()
	caption.add_child(_label(title,28,INK))
	frame.add_child(caption)
	return frame

func _default_portrait(age: int) -> Texture2D:
	var path := ""
	if age <= 4:
		path = "res://assets/age-%02d.webp" % age
	elif age < 10:
		path = "res://assets/age-07.webp"
	elif age < 15:
		path = "res://assets/age-13.webp"
	elif age >= 25:
		path = "res://assets/age-28.webp"
	if not path.is_empty() and ResourceLoader.exists(path):
		return load(path) as Texture2D
	return ADULT if age >= 20 else PROTAGONIST

func _scene_title() -> String:
	if DayState.place in ["avatar","gear"]:
		return str(STORY_TITLES[DayState.place])
	if DayState.age in DayState.ORACLE_AGES:
		return "%s세의 신탁" % DayState.age
	if DayState.age not in [17,18,19,20]:
		return "골목 끝 단칸방" if DayState.age == 0 else "%s세, 오늘의 기억" % DayState.age
	return str(SCHOOL_TITLES[DayState.age]) if DayState.place == "school" else str(STORY_TITLES[DayState.place])

func _render() -> void:
	for container in [section,dock]:
		for node in container.get_children():
			container.remove_child(node)
			node.queue_free()

	if DayState.awaiting_resume_choice:
		_show_start_menu()
		return

	var heading := HBoxContainer.new()
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation",0)
	identity.add_child(_label("타로 인생기",14,MUTED))
	identity.add_child(_label("%s세 · 생애 기록" % DayState.age,26))
	heading.add_child(identity)
	music_button = _button("음악 끄기" if music.playing else "음악 켜기",_toggle_music)
	music_button.flat = true
	music_button.size_flags_horizontal = SIZE_SHRINK_END
	heading.add_child(music_button)
	section.add_child(heading)

	section.add_child(_stat_row())
	section.add_child(_life_scene())
	for destination in [["school","학교"],["gym","운동장"],["room","내 방"],["gear","유품"],["avatar","내 초상"]]:
		var id := str(destination[0])
		var tab := _button(str(destination[1]),_select_location.bind(id))
		tab.toggle_mode = true
		tab.set_pressed_no_signal(DayState.place == id)
		tab.add_theme_stylebox_override("normal",_box(PAPERCOLOR,LINE,8,0))
		tab.add_theme_stylebox_override("pressed",_box(SELECTED,LINE,8,0))
		dock.add_child(tab)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	section.add_child(content)
	if DayState.place == "avatar":
		_avatar(content)
	elif DayState.place == "gear":
		_gear(content)
	elif DayState.age in DayState.ORACLE_AGES:
		_oracle(content)
	elif DayState.age not in [17,18,19,20]:
		_year_page(content)
	else:
		match DayState.place:
			"school": _school(content)
			"gym": _gym(content)
			_: _room(content)
		section.add_child(_day_record())

func _show_start_menu() -> void:
	section.add_child(_label("타로 인생기",26))
	section.add_child(_label("골목 끝 단칸방",20,TINT))
	section.add_child(_label("월세를 내고 나면 생활비가 빠듯한 집에서 태어난다.",17))
	section.add_child(_button("0세부터 시작",_start_from_birth,true))
	section.add_child(_button("%s세 이어하기" % DayState.age,_resume_life))

func _start_from_birth() -> void:
	if not DayState.start_over():
		section.add_child(_label("이전 저장을 보관할 수 없어요. 이어하기는 이용할 수 있어요.",16,MUTED))
		return
	_render()

func _resume_life() -> void:
	DayState.awaiting_resume_choice = false
	_render()

func _avatar(content: VBoxContainer) -> void:
	content.add_child(_label("내 얼굴로 사는 생애",20))
	content.add_child(_label("본인이 사용을 허락한 사진만 골라 주세요. 아래 생성 버튼을 누르면 사진이 OpenAI에 한 번 전송됩니다.",16,MUTED))
	var choose := _button("사진 고르기",_pick_photo)
	choose.disabled = GameService.portrait_busy
	content.add_child(choose)
	if GameService.selected_photo != null:
		var preview := TextureRect.new()
		preview.texture=GameService.selected_photo
		preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.custom_minimum_size=Vector2(84,84)
		preview.size_flags_horizontal=SIZE_SHRINK_BEGIN
		content.add_child(preview)
	var create := _button("본인 사진으로 진행",GameService.create_portraits,true)
	create.disabled = GameService.portrait_busy or GameService.selected_photo == null
	content.add_child(create)
	if not GameService.portrait_status.is_empty():
		content.add_child(_label(GameService.portrait_status,16,TINT))
	if GameService.portrait_sheet != null:
		var picker := OptionButton.new()
		picker.custom_minimum_size.y = _action_height()
		for age in GameService.PORTRAIT_AGES:
			picker.add_item("%s세 초상 미리 보기" % age,age)
			if age == preview_age:
				picker.select(picker.item_count-1)
		picker.item_selected.connect(func(index: int) -> void:
			preview_age=picker.get_item_id(index)
			_render()
		)
		content.add_child(picker)
		content.add_child(_button("기본 인물로 돌아가기",GameService.reset_portrait))
	content.add_child(_button("생애로 돌아가기",_select_location.bind("school")))

func _pick_photo() -> void:
	photo_dialog.popup_centered(Vector2i(520,420))

func _year_page(content: VBoxContainer) -> void:
	if DayState.age == 0:
		content.add_child(_label("낡은 단칸방에서 태어났다. 월세를 내고 나면 생활비가 빠듯했다.",20))
		content.add_child(_label("창문 아래로 밤늦게까지 골목을 오가는 발소리가 들렸다.",16,MUTED))
		content.add_child(_button("본인 사진 사용하기",_select_location.bind("avatar")))
	else:
		var story: String = CHILDHOOD_MEMORIES.get(DayState.age,"가족의 목소리와 창가의 빛이 오늘의 기억이 됐다.")
		if DayState.age >= 5:
			story = "학교가 끝난 뒤 골목에서 지윤을 만났다. 오늘 들은 이야기를 일기장에 남겼다."
		if DayState.age >= 12:
			story = "다른 사람의 선택을 지켜보며 내가 지키고 싶은 약속을 생각했다."
		if DayState.age >= 22:
			story = "푸른 문의 열쇠를 건넨 뒤에도 인연은 이어졌다. 오늘은 먼저 안부를 물었다."
		content.add_child(_label(story,17,MUTED))
	content.add_child(_button("%s세로 가기" % (DayState.age+1),_advance_memory,true))

func _advance_memory() -> void:
	if DayState.finish_prologue():
		_render()

func _oracle(content: VBoxContainer) -> void:
	if DayState.place != "room":
		content.add_child(_label("이번 해에는 신탁을 한 번 볼 수 있다.",18))
		content.add_child(_button("내 방에서 신탁 보기",_select_location.bind("room"),true))
		return
	if DayState.topic == "":
		content.add_child(_label("이번에 무엇을 물어볼까?",20))
		var labels := {"growth":"성장운 · 배움과 변화","bonds":"인연운 · 가족과 친구" if DayState.age<20 else "인연운 · 관계와 연애",
			"wealth":"재물운 · 자원과 기회","change":"전환운 · 달라지는 길"}
		for topic in ["growth","bonds","wealth","change"]:
			content.add_child(_button(labels[topic],_choose_topic.bind(topic)))
		return
	content.add_child(_label(DayState.TOPICS[DayState.topic],20))
	_card_row(content)
	var previous: Dictionary = DayState.prior_reading()
	if not previous.is_empty():
		content.add_child(_label("지난 %s세 · %s" % [int(previous.age),previous.note],15,MUTED))
	if not DayState.resolved:
		content.add_child(_button("이번 신탁 읽기",_read_oracle,true))
		return
	content.add_child(_label(DayState.note,17))
	content.add_child(_label(GameService.note_status if not GameService.note_status.is_empty() else DayState.note_source,14,MUTED))
	if DayState.age == DayState.LAST_AGE:
		content.add_child(_label("네 번의 신탁을 모두 읽었다.",17,TINT))
		content.add_child(_button("새 생애 시작",_restart,true))
	else:
		var advance := _button("%s세로 가기" % (DayState.age+1),_next_year,true)
		advance.disabled=GameService.note_busy
		content.add_child(advance)

func _choose_topic(topic: String) -> void:
	if DayState.select_topic(topic):
		selected_card=-1
		_render()

func _read_oracle() -> void:
	if DayState.reveal_oracle():
		if not OS.has_environment("TAROT_TEST"):
			GameService.request_note()
		_render()

func _day_record() -> VBoxContainer:
	var record := VBoxContainer.new()
	record.add_theme_constant_override("separation",8)
	record.add_child(HSeparator.new())
	record.add_child(_label("오늘의 기록",15,MUTED))
	var entries := [
		["지윤의 부탁 듣기","완료" if spoke_to_jiyun or DayState.choice!="" else "남음"],
		["올해의 기록 남기기","완료" if DayState.resolved else "남음"]
	]
	for entry in entries:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		var task := _label(entry[0],15)
		task.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(task)
		var status := _label(entry[1],14,TINT if entry[1]=="완료" else MUTED)
		status.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(status)
		record.add_child(row)
	return record

func _school(content: VBoxContainer) -> void:
	content.add_child(_label("방과 후, 지윤이 남아 있다",20))
	content.add_child(_label(str(SCHOOL_STORIES[DayState.age]),17,MUTED))
	var walk := _button("픽셀 학교 둘러보기",_open_pixel_school)
	walk.flat = true
	content.add_child(walk)
	if DayState.choice != "":
		content.add_child(_label("지윤의 편지를 받았다." if DayState.choice == "letter" else "지윤과 함께 방을 찾기로 했다.",17,TINT))
		content.add_child(_button("내 방으로 가기",_select_location.bind("room"),true))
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

func _gym(content: VBoxContainer) -> void:
	if DayState.age < 20:
		var practice := _button("체력 단련 · 행동력 2점",_train,true)
		practice.disabled = DayState.resolved or DayState.trained or DayState.capacity >= DayState.MAX_ENERGY or DayState.energy < 2
		content.add_child(practice)
		content.add_child(_label("단련 완료 · 내년 최대 행동력 +1" if DayState.trained else "단련하면 다음 해 최대 행동력이 1 늘어요.",15,MUTED))
	else:
		content.add_child(_label("학교 운동장을 마지막으로 둘러봤다.",17,MUTED))

func _gear(content: VBoxContainer) -> void:
	content.add_child(_label("옷 · 기워 붙인 외투",21))
	var image := TextureRect.new()
	image.texture = COAT
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(72,72)
	image.size_flags_horizontal = SIZE_SHRINK_BEGIN
	content.add_child(image)
	content.add_child(_label("착용하면 매년 신탁에서 카드 두 장을 한 번 바꿀 수 있다.",17,MUTED))
	if not DayState.coat_unlocked:
		content.add_child(_label("처음 실패하거나 20세 후일담을 보면 얻을 수 있어요.",16,TINT))
		return
	var wear := _button("외투 벗기" if DayState.coat_worn else "외투 장착",_toggle_coat,true)
	wear.disabled = not DayState.can_equip()
	content.add_child(wear)
	if wear.disabled:
		content.add_child(_label("장착 변경은 새 생애의 첫 행동 전에 할 수 있어요.",15,MUTED))

func _card_row(content: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	for index in range(3):
		var card := _button(DayState.ARCANA[DayState.hand[index]],_select_card.bind(index))
		card.custom_minimum_size.y = maxf(card.custom_minimum_size.y,64.0)
		card.disabled = not DayState.can_swap()
		card.toggle_mode = true
		card.set_pressed_no_signal(selected_card == index)
		row.add_child(card)
	content.add_child(row)
	var hint: String = "두 장을 골라 한 번 교환할 수 있어요." if DayState.can_swap() else "올해의 교환을 사용했어요." if DayState.swapped else "카드를 뽑힌 순서대로 읽어요."
	content.add_child(_label(hint,15,MUTED))

func _room(content: VBoxContainer) -> void:
	if DayState.choice == "":
		content.add_child(_label("학교에서 지윤을 만나고 돌아오자.",16,MUTED))
		content.add_child(_button("학교에서 지윤 만나기",_select_location.bind("school"),true))
		return
	if not DayState.resolved:
		if DayState.age == 19 and DayState.route == "":
			content.add_child(_label("푸른 문의 열쇠를 누구에게 건넬까?",20))
			content.add_child(_button("지윤에게 건네기 · 나는 방을 떠난다",_offer_key.bind("jiyun")))
			content.add_child(_button("집주인에게 맡기기 · 나는 방에 남는다",_offer_key.bind("owner")))
			return
		content.add_child(_label("지윤과 나눈 이야기를 기록한다.",16,MUTED))
		content.add_child(_button("올해의 기록 남기기",_reveal,true))
		return
	if DayState.age == 20:
		content.add_child(_label("빈방에 남은 온기" if DayState.route == "jiyun" else "다른 주소로 보낸 사진",22,TINT))
		content.add_child(_label("지윤이 그 방에서 옛 사진을 찾아 건넨다. 이제 친구가 그곳에서 자기 생활을 이어 간다." if DayState.route == "jiyun" else "나는 그 방에 남았다. 지윤의 새 주소를 적어, 이삿짐에서 나온 사진을 부친다.",17))
		content.add_child(_label("발견한 후일담 %s/2" % DayState.endings.size(),15,MUTED))
		content.add_child(_button("21세 시작",_next_year,true))
		return
	if DayState.age == 19:
		content.add_child(_label("지윤이 방을 얻었고, 나는 푸른 문을 나섰다." if DayState.route == "jiyun" else "나는 이 방에 남았다. 지윤은 새 방을 찾으러 떠났다.",17))
	if DayState.success:
		content.add_child(_label("지윤에게 잠시 머물 곳을 구했다. 해가 지기 전 함께 짐을 옮긴다.",17))
	else:
		content.add_child(_label("오늘은 방을 구하지 못했다. 지윤과 내일 함께 문을 두드리기로 했다.",17))
	if DayState.coat_unlocked and not DayState.success:
		content.add_child(_label("유품함에 기워 붙인 외투가 들어왔다.",15,TINT))
	content.add_child(_button("%s세 시작" % (DayState.age+1),_next_year,true))

func _select_location(location: String) -> void:
	DayState.select_location(location)
	_render()
	scroll.set_deferred("scroll_vertical",0)

func _toggle_music() -> void:
	if music.playing:
		music.stop()
	else:
		music.play()
	music_button.text = "음악 끄기" if music.playing else "음악 켜기"

func _open_pixel_school() -> void:
	get_tree().change_scene_to_file("res://scenes/pixel_yard.tscn")

func _choose(action: String) -> void:
	if DayState.choose(action):
		_render()

func _train() -> void:
	if DayState.train():
		_render()

func _offer_key(recipient: String) -> void:
	if DayState.offer_key(recipient):
		_render()

func _toggle_coat() -> void:
	if DayState.toggle_coat():
		_render()

func _select_card(index: int) -> void:
	if not DayState.can_swap():
		return
	if selected_card == index:
		selected_card = -1
	elif selected_card < 0:
		selected_card = index
	elif DayState.swap_cards(selected_card,index):
		selected_card = -1
	_render()

func _next_year() -> void:
	if DayState.advance_year():
		spoke_to_jiyun = false
		selected_card = -1
		_render()

func _reveal() -> void:
	if DayState.reveal():
		_render()

func _restart() -> void:
	spoke_to_jiyun = false
	selected_card = -1
	DayState.new_life()
	_render()

func _open_jiyun() -> void:
	var lines: Array[String] = ["있잖아. 집주인이 내일까지 방을 비우래.","주소를 적어 왔어. 잠깐 같이 찾아봐 줄래?"]
	match DayState.age:
		18: lines = ["작년에 갔던 푸른 문 기억해?","그 옆방이 비었대. 수업 끝나고 같이 가 볼래?"]
		19: lines = ["푸른 문의 열쇠가 네게 있다는 건 알아.","누구에게 맡기든, 오늘 안에 말해 줘."]
		20: lines = ["짐을 정리하다가 옛 사진을 찾았어.","우리, 그날 푸른 문 앞에서 많이 망설였지."]
	overlay.show()
	dialogue.open_dialogue("지윤",lines,JIYUN)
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
	var speaker := _label("",20,TINT)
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
