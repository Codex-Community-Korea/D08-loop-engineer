extends Control

const PAPERCOLOR := Color("#1b1916")
const PAPER := Color("#25221e")
const INK := Color("#faf2e5")
const MUTED := Color("#c9bdad")
const TINT := Color("#ebc792")
const TINT_INK := Color("#211a11")
const LINE := Color("#554d43")
const SELECTED := Color("#383027")
const PLACE_NAMES := {"school":"학교","gym":"운동장","room":"내 방","gear":"유품함","avatar":"내 초상","journal":"일기장"}
const STORY_TITLES := {"gym":"운동장","room":"일기장","gear":"다음 생애에 가져갈 것","avatar":"나이마다 달라지는 얼굴"}
const SCHOOL_TITLES := {17:"지윤의 부탁",18:"수습과 첫 의뢰",19:"푸른 문의 열쇠",20:"이삿짐 속 사진"}
const SCHOOL_STORIES := {
	17:"지윤이 잠시 짐을 맡길 곳을 찾고 있다. 골목 가게에서는 수습을 구한다는 종이를 내걸었다.",
	18:"가게 주인은 수리 수습에게 첫 일당을 준다. 지윤은 납품할 물건을 함께 손봐 달라는 부탁을 받았다.",
	19:"지윤은 당장 머물 방이 필요하다. 오늘 푸른 문의 열쇠를 누구에게 맡길지 집주인에게 알려야 한다.",
	20:"이삿짐에서 창가에 서 있는 옛 사진을 찾았다."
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
const StoryStage := preload("res://scripts/story_stage.gd")
const Catalog := preload("res://scripts/collection_catalog.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")
const SETTINGS_PATH := "user://tarot_preferences.cfg"
const MUSIC := preload("res://assets/room-theme.ogg")

var section: VBoxContainer
var dock: HBoxContainer
var scroll: ScrollContainer
var music: AudioStreamPlayer
var settings_dialog: AcceptDialog
var overlay: ColorRect
var dialogue: PBDialogueBox
var spoke_to_jiyun := false
var selected_card := -1
var photo_dialog: FileDialog
var card_dialog: AcceptDialog
var preview_age := 0
var collection_tier := 0
var collection_group := 0
var show_relics := false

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
	_build_settings()
	_render()
	_build_dialogue()
	photo_dialog = FileDialog.new()
	photo_dialog.access = FileDialog.ACCESS_FILESYSTEM
	photo_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	photo_dialog.use_native_dialog = true
	photo_dialog.filters = PackedStringArray(["*.jpg, *.jpeg, *.png ; 이미지 파일"])
	add_child(photo_dialog)
	photo_dialog.file_selected.connect(GameService.select_photo)
	card_dialog = AcceptDialog.new()
	card_dialog.ok_button_text = "닫기"
	add_child(card_dialog)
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
	var stage_scene := ""
	if DayState.place == "room" and DayState.age in DayState.ORACLE_AGES:
		stage_scene = "door" if DayState.age == 21 and DayState.door_seen else "oracle"
	elif (DayState.age == 18 and DayState.place == "school") or (DayState.age == 20 and DayState.place == "room"):
		stage_scene = "shop"
	if not stage_scene.is_empty():
		var stage := StoryStage.new()
		stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		frame.add_child(stage)
		stage.build(DayState.hand,DayState.topic != "",stage_scene)
	else:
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
	if DayState.place == "journal":
		return "일기장"
	if DayState.place in ["avatar","gear"]:
		return str(STORY_TITLES[DayState.place])
	if DayState.age == 21 and DayState.door_seen:
		return "푸른 문이 닫히는 날"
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
	heading.add_child(_settings_button())
	section.add_child(heading)

	section.add_child(_stat_row())
	section.add_child(_life_scene())
	for destination in [["school","학교"],["gym","운동장"],["room","내 방"],["gear","유품"],["avatar","내 초상"],["journal","일기장"]]:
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
	elif DayState.place == "journal":
		_oracle_journal(content)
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
	var heading := HBoxContainer.new()
	var title := _label("타로 인생기",26)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_settings_button())
	section.add_child(heading)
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
	if OS.get_name() == "Windows":
		var camera := _button("사진 찍기",_open_camera)
		camera.disabled = GameService.portrait_busy
		content.add_child(camera)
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

func _open_camera() -> void:
	var camera_roll := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES) + "/Camera Roll"
	if DirAccess.dir_exists_absolute(camera_roll):
		photo_dialog.current_dir = camera_roll
	if OS.shell_open("microsoft.windows.camera:") == OK:
		GameService.portrait_status = "카메라에서 사진을 찍고 돌아오세요. 사진 고르기에서 방금 찍은 사진을 선택할 수 있어요."
	else:
		GameService.portrait_status = "Windows 카메라를 열 수 없어요. 사진 파일을 골라 계속할 수 있어요."
	_render()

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
	if DayState.age == 21 and DayState.door_seen:
		_door_scene(content)
		return
	if DayState.place != "room":
		content.add_child(_label("이번 해에는 신탁을 한 번 볼 수 있다.",18))
		content.add_child(_button("내 방에서 신탁 보기",_select_location.bind("room"),true))
		return
	if DayState.topic == "":
		content.add_child(_label("보호자가 카드를 놓고 묻는다." if DayState.age == 1 else "카드를 놓고 묻는다.",20))
		for topic in ["bonds","change","growth","wealth"]:
			content.add_child(_button(DayState.TOPICS[topic],_choose_topic.bind(topic)))
		return
	content.add_child(_label(DayState.TOPICS[DayState.topic],20))
	if DayState.display_relic >= 0:
		var relic := Catalog.item(DayState.display_relic)
		var display := HBoxContainer.new()
		display.add_child(_relic_seal(relic.id))
		display.add_child(_label(relic.relic,15,TINT))
		content.add_child(display)
	_card_row(content)
	var previous: Dictionary = DayState.prior_reading()
	if not previous.is_empty():
		content.add_child(_label("지난 %s세 · %s" % [int(previous.age),previous.get("note","")],15,MUTED))
	if not DayState.resolved:
		content.add_child(_button("이번 신탁 읽기",_read_oracle,true))
		return
	content.add_child(_label(DayState.note,17))
	if DayState.age == 21:
		content.add_child(_button("마지막 상자 들기",func() -> void:
			if DayState.witness_door():
				_render_from_top()
		,true))
	elif DayState.age == DayState.LAST_AGE:
		if DayState.later_event_seen:
			content.add_child(_label(DayState.LATER_EVENT,17,TINT))
			content.add_child(_button("새 생애 시작",_restart,true))
		else:
			content.add_child(_button("동네 기록관에 가기",func() -> void:
				if DayState.witness_later_event():
					_render()
			,true))
	else:
		content.add_child(_button("%s세로 가기" % (DayState.age+1),_next_year,true))

func _oracle_journal(content: VBoxContainer, before := 32) -> void:
	content.add_child(_label("신탁에 남긴 카드와 단서",20))
	var found := false
	for entry: Dictionary in DayState.history:
		if not entry.has("topic") or int(entry.age) >= before:
			continue
		found = true
		content.add_child(_label("%s? ? %s" % [int(entry.age)," ? ".join(entry.get("cards",[]))],15,TINT))
		content.add_child(_label(str(entry.get("note","")),16,MUTED))
	if not found:
		content.add_child(_label("아직 읽은 신탁이 없다.",16,MUTED))

func _door_scene(content: VBoxContainer) -> void:
	var outcome: Dictionary = DayState.door_outcome()
	content.add_child(_label(DayState.DOOR_EVENT,20,TINT))
	content.add_child(_label("갈 곳 · %s\n곁에 있는 사람 · %s" % [outcome.place,outcome.companion],17))
	content.add_child(_label(outcome.text,17))
	if not DayState.comparison.is_empty():
		content.add_child(_button("19세 열쇠 선택 다시 하기",func() -> void:
			if DayState.replay_key_choice():
				_render_from_top()
		,true))
	content.add_child(_button("22세로 가기",_next_year))
	_oracle_journal(content,21)

func _render_from_top() -> void:
	_render()
	scroll.set_deferred("scroll_vertical",0)

func _choose_topic(topic: String) -> void:
	if DayState.select_topic(topic):
		selected_card=-1
		_render_from_top()

func _read_oracle() -> void:
	if DayState.reveal_oracle():
		_render()

func _day_record() -> VBoxContainer:
	var record := VBoxContainer.new()
	record.add_theme_constant_override("separation",8)
	record.add_child(HSeparator.new())
	record.add_child(_label("수입과 일감" if DayState.age >= 18 else "오늘의 기록",15,TINT))
	var entries := [["올해의 기록 남기기","완료" if DayState.resolved else "남음"]]
	if DayState.age >= 18:
		entries.append(["수리 수습","시작" if DayState.repair_practice else "미참여"])
		entries.append(["새 방 보증금","%s / 60만 원" % DayState.deposit])
		entries.append(["지윤과 공동 작업","작업실 제안" if DayState.workshop_ready else "첫 의뢰 확보" if DayState.shared_order else "미참여"])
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
		if entry[0] == "새 방 보증금":
			var deposit_bar := ProgressBar.new()
			deposit_bar.show_percentage = false
			deposit_bar.custom_minimum_size.y = 6
			deposit_bar.max_value = 60
			deposit_bar.value = DayState.deposit
			deposit_bar.add_theme_stylebox_override("background",_box(LINE,LINE,2,0))
			deposit_bar.add_theme_stylebox_override("fill",_box(TINT,TINT,2,0))
			record.add_child(deposit_bar)
	return record

func _school(content: VBoxContainer) -> void:
	content.add_child(_label(str(SCHOOL_TITLES[DayState.age]),20))
	content.add_child(_label(str(SCHOOL_STORIES[DayState.age]),17,MUTED))
	if DayState.age == 17:
		var walk := _button("픽셀 학교 둘러보기",_open_pixel_school)
		walk.flat = true
		content.add_child(walk)
		if DayState.choice == "":
			if not spoke_to_jiyun:
				content.add_child(_button("지윤에게 말 걸기",_open_jiyun,true))
				return
			var letter := _button("편지 받기 · 행동력 1점",_choose.bind("letter"))
			letter.disabled = DayState.energy < 1
			content.add_child(letter)
			var promise := _button("빈방을 함께 알아보기 · 행동력 2점",_choose.bind("promise"))
			promise.disabled = DayState.energy < 2
			content.add_child(promise)
			return
	if DayState.age == 18 and not DayState.resolved:
		var repair := _button("수리 수습 시작 · 행동력 2점",_prepare.bind("repair"))
		repair.tooltip_text = "첫 일당 20만 원을 보증금으로 모은다."
		repair.disabled = DayState.repair_practice or DayState.energy < 2
		content.add_child(repair)
		var order := _button("지윤과 첫 의뢰 받기 · 행동력 2점",_prepare.bind("order"))
		order.tooltip_text = "지윤과 맡을 일감을 확보한다."
		order.disabled = DayState.shared_order or DayState.energy < 2
		content.add_child(order)
	content.add_child(_button("내 방으로 가기",_select_location.bind("room"),true))

func _prepare(action: String) -> void:
	if DayState.prepare(action):
		_render()

func _gym(content: VBoxContainer) -> void:
	if DayState.age < 20:
		var practice := _button("체력 단련 · 행동력 2점",_train,true)
		practice.disabled = DayState.resolved or DayState.trained or DayState.capacity >= DayState.MAX_ENERGY or DayState.energy < 2
		content.add_child(practice)
		content.add_child(_label("단련 완료 · 내년 최대 행동력 +1" if DayState.trained else "단련하면 다음 해 최대 행동력이 1 늘어요.",15,MUTED))
	else:
		content.add_child(_label("학교 운동장을 마지막으로 둘러봤다.",17,MUTED))

func _gear(content: VBoxContainer) -> void:
	_collection(content)
	content.add_child(HSeparator.new())
	_coat(content)

func _collection(content: VBoxContainer) -> void:
	var unlocked := 0
	for id in range(Catalog.GROUPS.size()*5):
		var entry := Catalog.item(id)
		if int(DayState.catalog_counts.get(entry.metric,0)) >= int(entry.target):
			unlocked += 1
	var total := Catalog.GROUPS.size()*5
	content.add_child(_label("%s · %d / %d" % ["유품 도감" if show_relics else "업적 도감",unlocked,total],21))
	var view_buttons := HBoxContainer.new()
	for view in [false,true]:
		var tab := _button("유품" if view else "업적",func() -> void:
			show_relics = view
			_render()
		,view == show_relics)
		view_buttons.add_child(tab)
	content.add_child(view_buttons)

	var difficulties := OptionButton.new()
	for title in Catalog.TIERS:
		difficulties.add_item(title)
	difficulties.select(collection_tier)
	difficulties.item_selected.connect(func(index: int) -> void:
		collection_tier = index
		collection_group = [0,10,16][index]
		_render()
	)
	difficulties.custom_minimum_size.y = _action_height()
	content.add_child(difficulties)

	var categories := OptionButton.new()
	for index in range(Catalog.GROUPS.size()):
		if Catalog.tier(index) == collection_tier:
			categories.add_item(Catalog.GROUPS[index][1],index)
			if index == collection_group:
				categories.select(categories.item_count-1)
	categories.item_selected.connect(func(index: int) -> void:
		collection_group = categories.get_item_id(index)
		_render()
	)
	categories.custom_minimum_size.y = _action_height()
	content.add_child(categories)
	for step in range(5):
		_collection_entry(content,Catalog.item(collection_group*5 + step))

func _collection_entry(content: VBoxContainer, entry: Dictionary) -> void:
	var current := int(DayState.catalog_counts.get(entry.metric,0))
	var unlocked := current >= int(entry.target)
	var row := HBoxContainer.new()
	var details := VBoxContainer.new()
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(_relic_seal(entry.id))
	row.add_child(details)
	var name_text: String = entry.relic if show_relics else entry.achievement
	details.add_child(_label(name_text,17,TINT if unlocked else INK))
	var caption := "%d / %d%s" % [mini(current,int(entry.target)),entry.target,entry.unit]
	details.add_child(_label(caption,14,MUTED))
	if not show_relics:
		details.add_child(_label("보상 · %s" % entry.relic,14,Catalog.TIER_COLORS[entry.tier]))
	elif unlocked:
		var action := "전시에서 빼기" if DayState.display_relic == entry.id else "신탁에 전시하기"
		details.add_child(_button(action,_display_relic.bind(entry.id)))
	content.add_child(row)

func _relic_seal(id: int) -> TextureRect:
	var stamp := TextureRect.new()
	stamp.texture = Catalog.seal(id)
	stamp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stamp.custom_minimum_size = Vector2(32,30)
	stamp.size_flags_vertical = SIZE_SHRINK_BEGIN
	return stamp

func _display_relic(id: int) -> void:
	if DayState.select_display_relic(id):
		_render()

func _coat(content: VBoxContainer) -> void:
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
		var arcana: int = DayState.hand[index]
		var card := OracleCard.new()
		var caption: String = DayState.ARCANA[arcana]
		card.configure(arcana,caption,selected_card == index)
		card.pressed.connect(_inspect_card.bind(index))
		row.add_child(card)
	content.add_child(row)
	if DayState.can_swap():
		content.add_child(_label("두 장을 골라 한 번 교환할 수 있어요.",15,MUTED))
func _inspect_card(index: int) -> void:
	for child in card_dialog.get_children():
		if child.name == "CardDetail":
			card_dialog.remove_child(child)
			child.queue_free()
	var details := VBoxContainer.new()
	details.name = "CardDetail"
	card_dialog.title = DayState.ARCANA[DayState.hand[index]]
	card_dialog.add_child(details)
	var art := TextureRect.new()
	art.texture = OracleCard.artwork(DayState.hand[index])
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var height := clampf(get_viewport_rect().size.y - 220.0,180.0,480.0)
	art.custom_minimum_size = Vector2(height * 2.0 / 3.0,height)
	details.add_child(art)
	if DayState.can_swap():
		var caption := "교환 카드로 선택" if selected_card != index else "선택 취소"
		details.add_child(_button(caption,func() -> void:
			card_dialog.hide()
			_select_card(index)
		))
	card_dialog.reset_size()
	card_dialog.popup_centered()

func _room(content: VBoxContainer) -> void:
	if DayState.age == 17 and DayState.choice == "":
		content.add_child(_button("학교로 가기",_select_location.bind("school"),true))
		return
	if not DayState.resolved:
		match DayState.age:
			19:
				if DayState.route == "":
					content.add_child(_label("푸른 문의 열쇠를 누구에게 건넬까?",20))
					content.add_child(_button("지윤에게 건네기 · 나는 방을 떠난다",_offer_key.bind("jiyun")))
					content.add_child(_button("집주인에게 맡기기 · 나는 방에 남는다",_offer_key.bind("owner")))
					return
			20:
				if DayState.route == "jiyun" and not DayState.shared_order:
					content.add_child(_label("함께 맡은 의뢰가 없어 아직 작업 공간을 제안받지 못했다.",16,MUTED))
				elif DayState.route != "":
					var work := "수리 일당 40만 원 모으기 · 행동력 2점"
					if DayState.route == "jiyun":
						work = "지윤과 의뢰 마무리 · 행동력 2점"
					var action := _button(work,func() -> void:
						if DayState.finish_preparation():
							_render()
					,true)
					action.disabled = DayState.energy < 2
					content.add_child(action)
					content.add_child(_button("오늘 일은 쉬고 기록 남기기",_reveal))
					return
		content.add_child(_button("올해의 기록 남기기",_reveal,true))
		return
	match DayState.age:
		17:
			content.add_child(_label("지윤이 잠시 짐을 둘 자리를 구했다." if DayState.success else "아직 지윤의 짐을 둘 곳을 찾지 못했다. 내일 다시 알아보기로 했다.",17))
			if DayState.coat_unlocked and not DayState.success:
				content.add_child(_label("유품함에 기워 붙인 외투가 들어왔다.",15,TINT))
		19:
			content.add_child(_label("지윤에게 열쇠를 건넸다. 나는 먼저 이모 집으로 짐을 옮긴다." if DayState.route == "jiyun" else "나는 푸른 문의 방에 남았다. 지윤은 오늘 밤부터 다른 곳에서 지낸다.",17))
		20:
			content.add_child(_label("작업실 제안 · 첫 의뢰 완료" if DayState.workshop_ready else "새 방 보증금 마련" if DayState.deposit >= 60 else "이사 준비를 이어 간다.",17,TINT))
	content.add_child(_button("%s세 시작" % (DayState.age+1),_next_year,true))

func _select_location(location: String) -> void:
	DayState.select_location(location)
	_render()
	scroll.set_deferred("scroll_vertical",0)

func _settings_button() -> Button:
	var button := _button("설정",_open_settings)
	button.add_theme_font_size_override("font_size",14)
	button.flat = true
	button.size_flags_horizontal = SIZE_SHRINK_END
	return button

func _open_settings() -> void:
	settings_dialog.popup_centered()

func _build_settings() -> void:
	settings_dialog = AcceptDialog.new()
	settings_dialog.title = "환경 설정"
	settings_dialog.ok_button_text = "닫기"
	add_child(settings_dialog)

	var preferences := ConfigFile.new()
	var testing := OS.has_environment("TAROT_TEST")
	if not testing:
		preferences.load(SETTINGS_PATH)
	var fields := VBoxContainer.new()
	fields.custom_minimum_size.x = 246
	fields.add_theme_constant_override("separation",10)
	settings_dialog.add_child(fields)
	fields.add_child(_label("게임 버전 · %s" % ProjectSettings.get_setting("application/config/version"),18,TINT))
	var audio := CheckButton.new()
	audio.text = "배경 음악"
	audio.custom_minimum_size.y = _action_height()
	audio.button_pressed = bool(preferences.get_value("audio","music",false))
	fields.add_child(audio)
	if audio.button_pressed:
		music.play()
	audio.toggled.connect(func(enabled: bool) -> void:
		if enabled:
			music.play()
		else:
			music.stop()
		if not testing:
			preferences.set_value("audio","music",enabled)
			if preferences.save(SETTINGS_PATH) != OK:
				push_warning("Could not save settings.")
	)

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
		_render_from_top()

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
		_render_from_top()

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
