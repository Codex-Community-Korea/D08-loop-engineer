extends Control

const LifeTheme := preload("res://scripts/life_theme.gd")
const PAPERCOLOR := LifeTheme.BACKGROUND
const PAPER := LifeTheme.SURFACE
const INK := LifeTheme.INK
const MUTED := LifeTheme.MUTED
const TINT := LifeTheme.GOLD
const LINE := LifeTheme.LINE
const STORY_TITLES := {"gym":"운동장","room":"일기장","gear":"다음 생애에 가져갈 것","avatar":"나이마다 달라지는 얼굴"}
const SCHOOL_TITLES := {17:"진로 상담",18:"졸업 후 준비",19:"대학과 취업",20:"첫 연락"}
const ORACLE_TOPICS := {
	"growth":"배움과 일에서 마주칠 변화",
	"bonds":"가족이나 친구와 이어질 인연",
	"wealth":"돈과 살림에서 남게 될 것",
	"change":"살던 곳과 생활이 달라질 조짐",
}
const SCHOOL_STORIES := {
	17:"학교 진로실에서 일자리와 대학 안내문을 나눠 준다. 같은 반 지윤이 쉬는 시간에 같이 보자고 한다.",
	18:"2008년 금융위기 뒤 학교 게시판의 채용 공고가 줄었다. 현장실습을 알아보거나 대학 전공과 장학금 자료를 찾을 수 있다.",
	19:"아직 부모님과 살고 있다. 학교를 마치기 전에 대학으로 갈지 회사 일을 시작할지 생각해 본다.",
	20:"지원했던 곳에서 연락이 오기 시작했다. 부모님은 지금 집의 계약이 끝나면 이사할 집을 알아보고 있다."
}
const CHILDHOOD_MEMORIES := {
	2:"비가 들이치면 창가에 대야를 받쳤다. 물이 떨어지는 소리를 세다가 잠들었다.",
	3:"동네 도서관에서 그림책을 빌렸다. 집에 와서는 가족에게 책장을 한 장씩 넘겨 줬다.",
	4:"냉장고 달력에 어머니가 쉬는 날을 동그라미 쳤다. 그 밑에 내가 그린 가족 그림을 붙였다."
}
const JIYUN := preload("res://assets/jiyun.png")
const MAP_ART := preload("res://assets/neighborhood.webp")
const ROOM_ART := preload("res://assets/room.webp")
const PROTAGONIST := preload("res://assets/protagonist.webp")
const ADULT := preload("res://assets/age-20.webp")
const StoryStage := preload("res://scripts/story_stage.gd")
const Catalog := preload("res://scripts/collection_catalog.gd")
const SchoolPaths := preload("res://scripts/school_paths.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")
const LifeDialogue := preload("res://scripts/life_dialogue.gd")
const TarotFan := preload("res://scripts/tarot_fan.gd")
const LifeEndingCard := preload("res://scripts/life_ending_card.gd")
const SETTINGS_PATH := "user://tarot_preferences.cfg"
const MUSIC := preload("res://assets/room-theme.ogg")

var section: VBoxContainer
var scroll: ScrollContainer
var _footer: VBoxContainer
var _turn_panel: PanelContainer
var _footer_content: VBoxContainer
var music: AudioStreamPlayer
var settings_dialog: Window
var reset_dialog: ConfirmationDialog
var rank_dialog: AcceptDialog
var rank_table: VBoxContainer
var rank_filter: OptionButton
var _rank_submit: Button
var _rank_status: Label
var _rank_request_id := 0
var _rank_submitting := false
var slot_buttons: VBoxContainer
var slot_scroll: ScrollContainer
var slot_status: Label
var overlay: ColorRect
var dialogue: PBDialogueBox
var spoke_to_jiyun := false
var selected_card := -1
var photo_dialog: FileDialog
var card_dialog: AcceptDialog
var _investment_detail: AcceptDialog
var preview_age := 0
var journal_page := 0
var collection_tier := 0
var collection_group := 0
var show_relics := true
var gear_filter := 0
var _plan := ""
var _activity_result := ""
var _show_prior_omen := false
var _layout: VBoxContainer
var _life_status: PanelContainer
var _share_dialog: FileDialog
var _share_status := ""
var _dorm_reveal_from := -1
var _showed_childhood_reward := false
var _reveal_relocation := false
var _exporting := false
var _showing_ending := false

func _ready() -> void:
	_plan = DayState.neighborhood_panel
	DayState.neighborhood_panel = ""
	get_window().title = "타로 인생기 · 심사 시연" if DayState.judge_demo else "타로 인생기 · 1990년"
	theme = LifeTheme.build()
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_min_size(Vector2i(360, 560))
	var background := ColorRect.new()
	background.color = PAPERCOLOR
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","top","right","bottom"]:
		margin.add_theme_constant_override("margin_" + side,24)
	add_child(margin)
	_layout = VBoxContainer.new()
	_layout.add_theme_constant_override("separation",12)
	margin.add_child(_layout)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_layout.add_child(scroll)
	section = VBoxContainer.new()
	section.size_flags_horizontal = SIZE_EXPAND_FILL
	section.add_theme_constant_override("separation",20)
	scroll.add_child(section)
	_footer = VBoxContainer.new()
	_footer.add_theme_constant_override("separation",8)
	_layout.add_child(_footer)
	_turn_panel = PanelContainer.new()
	var turn_style := LifeTheme.box(PAPERCOLOR,Color.TRANSPARENT,0,0)
	turn_style.set_content_margin_all(0)
	_turn_panel.add_theme_stylebox_override("panel",turn_style)
	_turn_panel.hide()
	_footer.add_child(_turn_panel)
	_footer_content = VBoxContainer.new()
	_footer_content.add_theme_constant_override("separation",8)
	_turn_panel.add_child(_footer_content)
	_footer_content.child_order_changed.connect(_update_turn_visibility)

	music = AudioStreamPlayer.new()
	var recording := MUSIC.duplicate() as AudioStreamOggVorbis
	recording.loop = true
	music.stream = recording
	music.volume_db = -18
	add_child(music)
	_build_settings()
	_build_ranking()
	_share_dialog = FileDialog.new()
	_share_dialog.title = "마지막 장 이미지 저장"
	_share_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_share_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_share_dialog.filters = PackedStringArray(["*.png ; PNG 이미지"])
	add_child(_share_dialog)
	_share_dialog.file_selected.connect(_save_ending_image)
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
	_investment_detail = AcceptDialog.new()
	_investment_detail.title = "투자 상세보기"
	_investment_detail.ok_button_text = "닫기"
	add_child(_investment_detail)
	GameService.changed.connect(_render)
	get_window().size_changed.connect(_fit_hit_targets)
	_fit_hit_targets()
	if DayState.open_settings_on_arrival:
		DayState.open_settings_on_arrival = false
		_open_settings.call_deferred()
	if DayState.open_rank_on_arrival:
		DayState.open_rank_on_arrival = false
		_open_ranking.call_deferred()
	if DayState.open_friend_on_arrival:
		DayState.open_friend_on_arrival = false
		if DayState.choice == "":
			_open_jiyun.call_deferred()

func _box(fill: Color, edge: Color, radius: int, width: int = 1) -> StyleBoxFlat:
	return LifeTheme.box(fill,edge,radius,width)

func _label(content: String, size: int = 16, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.language = "ko"
	label.add_theme_constant_override("line_spacing",5)
	if size >= 20:
		label.add_theme_font_override("font",LifeTheme.HEADING)
	return label

func _button(caption: String, callback: Callable, prominent := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = _action_height()
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	if prominent:
		LifeTheme.accent(button)
	return button

func _action_height() -> float:
	return LifeTheme.touch_height(get_window().size)

func _fit_hit_targets() -> void:
	var height := _action_height()
	for node in find_children("*","Button",true,false):
		var button := node as Button
		button.custom_minimum_size.y = maxf(height,float(button.get_meta("touch_height",48)))
	if dialogue != null:
		var next := dialogue.get_node("Panel/Next") as Button
		next.offset_top = -height - 8
		dialogue.body_label.offset_bottom = -height - 16

func _life_scene(door_visual := "") -> Control:
	var frame := Control.new()
	frame.custom_minimum_size.y = {0:192,2:152,5:200,8:200,10:200,17:200,18:200}.get(DayState.age,232)
	frame.clip_contents = true
	var stage_scene := ""
	if not door_visual.is_empty():
		frame.custom_minimum_size.y = 152
		stage_scene = door_visual
	elif DayState.place == "room" and DayState.is_oracle_age():
		stage_scene = "door" if DayState.age == 21 and DayState.door_seen else "oracle"
	elif DayState.place != "avatar":
		match DayState.age:
			5: stage_scene = "library" if DayState.childhood_support == "growth" else "home"
			8: stage_scene = "family_budget"
			10: stage_scene = "library"
			17,18: stage_scene = "classroom"
			_: stage_scene = "home"
	if not stage_scene.is_empty():
		var stage := StoryStage.new()
		stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		frame.add_child(stage)
		stage.build(DayState.hand,DayState.topic,stage_scene)
		if stage_scene not in ["door","door_open"]:
			stage.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	else:
		var backdrop := TextureRect.new()
		if DayState.age == 0:
			var window_view := AtlasTexture.new()
			window_view.atlas = ROOM_ART
			window_view.region = Rect2(0,0,ROOM_ART.get_width(),350)
			backdrop.texture = window_view
		else:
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
		return "가족이 이사하는 날"
	if DayState.is_oracle_age():
		return "%s세의 신탁" % DayState.age
	if DayState.age == 2:
		return "처음 맡기는 시간"
	if DayState.age not in [17,18,19,20]:
		return "부모님과 살던 아파트" if DayState.age <= 1 else "%s세, 오늘의 기억" % DayState.age
	return str(SCHOOL_TITLES[DayState.age]) if DayState.place == "school" else str(STORY_TITLES[DayState.place])

func _render() -> void:
	if DayState.age != 5:
		_showed_childhood_reward = false
	if is_instance_valid(_life_status):
		_layout.remove_child(_life_status)
		_life_status.queue_free()
		_life_status = null
	for node in section.get_children():
		section.remove_child(node)
		node.queue_free()
	for node in _footer_content.get_children():
		_footer_content.remove_child(node)
		node.queue_free()
	for node in _footer.get_children():
		if node != _turn_panel:
			_footer.remove_child(node)
			node.queue_free()
	_footer.hide()

	if not DayState.life_ended or DayState.awaiting_resume_choice:
		_showing_ending = false
		_share_status = ""
	if DayState.awaiting_resume_choice:
		_show_start_menu()
		return
	if DayState.life_ended:
		if DayState.judge_demo:
			section.add_child(_label("심사 시연 · 마지막 장 체크포인트",16,TINT))
		_life_summary(section)
		return
	_life_status = LifeTheme.life_status()
	_layout.add_child(_life_status)
	_layout.move_child(_life_status,0)
	_build_footer()

	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation",12)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation",8)
	var spacer := Control.new()
	spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	navigation.add_child(spacer)
	var ranking := _nav_button("랭킹",_open_ranking)
	LifeTheme.navigation_pill(ranking)
	navigation.add_child(ranking)
	var settings := _settings_button()
	LifeTheme.navigation_pill(settings)
	navigation.add_child(settings)
	var date := "%d년" % (DayState.BIRTH_YEAR + DayState.age)
	if DayState.judge_demo:
		date += " · 심사 시연"
	var date_label := _label(date,16,MUTED)
	date_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	date_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	navigation.add_child(date_label)
	navigation.move_child(date_label,0)
	header.add_child(navigation)
	var identity := VBoxContainer.new()
	identity.add_theme_constant_override("separation",4)
	var reading: bool = DayState.is_oracle_age() and DayState.place == "tarot" and (
		DayState.age == 0 or _plan == "oracle" or DayState.topic != ""
	)
	var moving_day: bool = DayState.age == 21 and DayState.door_seen and DayState.place == "room"
	var scene_has_heading: bool = DayState.age in [5,8,10,42] and DayState.place in ["room","school"] and _plan == ""
	var page_titles := {"relationships":"인연","journal":"일기장","gear":"아이템","bank":"동네 은행"}
	if reading:
		identity.add_child(_label("태어난 날의 신탁" if DayState.age == 0 else "신탁",36))
	elif page_titles.has(DayState.place):
		identity.add_child(_label(page_titles[DayState.place],32))
	elif DayState.age == 0 and DayState.place not in ["bank","journal","gear"]:
		identity.add_child(_label("타로 인생기",36))
	elif not moving_day and not scene_has_heading and not _show_scene_art() and DayState.place in ["room","school"] and _plan in ["","review"]:
		identity.add_child(_label("%d세의 기록" % DayState.age,28))
	if DayState.place in ["room","school"] and _plan == "" and not reading and not moving_day and not scene_has_heading:
		identity.add_child(_label(DayState.live_rank_summary(),15,MUTED))
	if identity.get_child_count() > 0:
		header.add_child(identity)
	else:
		identity.free()
	section.add_child(header)
	if not moving_day and _show_scene_art() and _plan in ["","review"]:
		section.add_child(_label(_scene_title(),22))
		if DayState.age != 2 or DayState.childhood_support != "":
			section.add_child(_life_scene())
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	section.add_child(content)
	if DayState.age in range(12,21) and _plan in ["","review"] and DayState.place in ["school","room"]:
		_fate_preparation(content)
	if DayState.place == "room" and DayState.age >= 22 and not DayState.life_ended and _plan == "":
		content.add_child(_button("주거 · 이사 알아보기",_open_housing))
	if _activity_result != "":
		content.add_child(_label(_activity_result,17,TINT))
	elif _plan == "" and DayState.previous_year_summary != "" and DayState.place == "school":
		content.add_child(_label("지난해 · " + DayState.previous_year_summary,15,TINT))
	if DayState.place == "relationships":
		_relationships(content)
	elif DayState.place == "tarot":
		if reading:
			_oracle(content)
		else:
			_tarot_house(content)
	elif DayState.place == "bank":
		if DayState.age < 20:
			content.add_child(_label("뱅킹과 모의 투자는 20세부터 이용할 수 있어요.",16,MUTED))
		else:
			_money_panel(content)
		content.add_child(_button("동네로 돌아가기",_open_neighborhood))
	elif _plan in ["study","work","train","friend","network","leisure","rest","goal","housing"]:
		_quick_activity(content)
		return
	elif DayState.place == "avatar":
		_avatar(content)
	elif DayState.place == "gear":
		_gear(content)
	elif DayState.place == "journal":
		_oracle_journal(content)
		_life_timeline(content)
		content.add_child(_button("올해 장면으로 돌아가기",_select_location.bind(DayState.year_location())))
		_annual_menu(content)
		_public_goals(content)
	elif DayState.place == "gym" and DayState.age >= 5:
		_gym(content)
		if not DayState.is_oracle_age() and DayState.age not in [17,18,19,20]:
			content.add_child(_button("올해 기록으로 돌아가기",_select_location.bind("room")))
		else:
			content.add_child(_button("내 방으로 가기",_select_location.bind("room")))
	elif DayState.is_oracle_age():
		if _plan == "review":
			_year_review(content)
		_oracle(content)
	elif DayState.age not in [17,18,19,20]:
		if _plan == "review":
			_year_review(content)
		_year_page(content)
	else:
		if _plan == "review":
			_year_review(content)
		match DayState.place:
			"school": _school(content)
			_: _room(content)
		section.add_child(_day_record())

	if DayState.place in ["school","room"] and DayState.age in range(7,19) and _plan == "":
		_school_year(content)
	if DayState.place == "school" and not DayState.life_ended and (
		DayState.age >= DayState.business_start_age() or (DayState.route == "founder" and DayState.age >= 22)
	):
		_business_goals(content)

func _school_year(content: VBoxContainer) -> void:
	content.add_child(HSeparator.new())
	var grade := SchoolPaths.grade_name(DayState.age)
	var path: String = DayState.high_school_path()
	if DayState.age >= 16 and path != "":
		grade = str(SchoolPaths.HIGH_SCHOOLS[path][0]) + " · " + grade
	content.add_child(_label(grade,19,TINT))
	var completed: Dictionary = DayState.school_choice_for(DayState.age)
	if not completed.is_empty():
		content.add_child(_label(str(completed.detail),16))
		return
	if DayState.resolved:
		return
	var available: bool = DayState.can_choose_grade()
	if DayState.age == 15:
		for school in SchoolPaths.HIGH_SCHOOLS:
			var option: Array = SchoolPaths.HIGH_SCHOOLS[school]
			var choice_button := _button("%s 선택 · 행동력 1점" % option[0],func() -> void:
				if DayState.choose_high_school(school):
					_render_from_top()
			)
			choice_button.disabled = not available
			choice_button.tooltip_text = option[1]
			content.add_child(choice_button)
			content.add_child(_label(option[1],14,MUTED))
		return
	for index in SchoolPaths.GRADES[DayState.age].size():
		var option: Array = SchoolPaths.GRADES[DayState.age][index]
		var action := _button("%s · %s" % [option[0],SchoolPaths.EFFECT_LABELS[option[1]]],func() -> void:
			if DayState.choose_grade_activity(index):
				_render_from_top()
		)
		action.tooltip_text = "행동력 1점"
		action.disabled = not available
		content.add_child(action)

func _life_summary(content: VBoxContainer) -> void:
	var ending := LifeEndingCard.new()
	content.add_child(ending)
	if not _showing_ending:
		_showing_ending = true
		ending.modulate.a = 0.0
		ending.create_tween().tween_property(ending,"modulate:a",1.0,0.32).set_ease(Tween.EASE_OUT)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation",4)
	content.add_child(details)
	details.add_child(_label("현금 %s · 운동 %d회 · 공부 %d회" % [
		_won(DayState.cash),DayState.training_total,int(DayState.annual_counts.get("study",0))
	],16,MUTED))
	if DayState.public_role > 0:
		details.add_child(_label(DayState.PUBLIC_ROLES[DayState.public_role],16))
	if DayState.business_level > 0:
		details.add_child(_label(DayState.BUSINESS_LEVELS[DayState.business_level],16))
	_life_timeline(content,3)
	if not _share_status.is_empty():
		_footer_content.add_child(_label(_share_status,16))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",8)
	actions.add_child(_button("동네 지도",_open_neighborhood))
	actions.add_child(_button("생애 저장과 설정",_open_settings))
	_footer_content.add_child(actions)
	var share := _button("공유 이미지 저장",_choose_ending_path,true)
	share.disabled = _exporting
	_footer_content.add_child(share)
	_footer.show()

func _choose_ending_path() -> void:
	_share_dialog.current_file = "tarot-life-%d-%d.png" % [DayState.active_slot+1,DayState.age]
	_share_dialog.popup_centered_ratio(0.88)

func _save_ending_image(path: String) -> void:
	if _exporting or not DayState.life_ended:
		return
	_exporting = true
	var error := await LifeEndingCard.save_png(self,path if path.get_extension().to_lower() == "png" else path + ".png")
	_exporting = false
	_share_status = "PNG 이미지를 저장했어요." if error == OK else "이미지를 저장하지 못했어요. 다른 위치를 골라 주세요."
	_render()

func _won(amount: int) -> String:
	return DayState.format_won(amount)

func _quick_activity(content: VBoxContainer) -> void:
	match _plan:
		"train":
			_gym(content)
		"goal":
			_goal_panel(content)
		"housing":
			_housing_panel(content)
		_:
			_annual_menu(content,_plan)
	content.add_child(_button("동네로 돌아가기",_open_neighborhood))

func _year_review(content: VBoxContainer) -> void:
	content.add_child(_label("올해 정리",22,TINT))
	content.add_child(_label("공부 %d회 · 운동 %d회 · 근무 %d회" % [
		int("study" in DayState.annual_done),DayState.workouts_year,int("work" in DayState.annual_done)
	],16))
	var change: int = DayState.operating_result()
	content.add_child(_label("현금 %s · 순자산 %s" % [_won(DayState.cash),_won(DayState.net_assets())],16))
	content.add_child(_label("올해 손익 %s%s · 스트레스 %d / %d" % [
		"+" if change > 0 else "",_won(change),DayState.stress,DayState.MAX_STRESS],16))
	if DayState.year_goal != "":
		content.add_child(_label("올해 목표 · %s · %s" % [
			DayState.YEAR_GOALS[DayState.year_goal],"달성" if DayState.year_goal_met() else "진행 중"],16,TINT))
	if DayState.savings > 0 or DayState.debt > 0:
		content.add_child(_label("연말 예정 · 예금 이자 +%s · 대출 이자 −%s" % [
			_won(DayState.savings / 50),_won(ceili(DayState.debt*0.06))],15,MUTED))
	if DayState.annual_rent() > 0:
		content.add_child(_label("연말 월세 예정 · " + _won(DayState.annual_rent()),15,MUTED))
	if DayState.energy > 0 and not DayState.resolved:
		content.add_child(_label("행동력 %d점이 남아 있습니다. 동네 지도로 돌아가 더 쓸 수 있습니다." % DayState.energy,15,MUTED))
	content.add_child(HSeparator.new())

func _goal_panel(content: VBoxContainer) -> void:
	content.add_child(_label("올해 목표",22,TINT))
	content.add_child(_label("달성한 해에는 연말 스트레스가 8 줄어듭니다. 달성 기록 %d회" % DayState.goals_met,16))
	if DayState.year_goal != "":
		content.add_child(_label("%s · %s" % [
			DayState.YEAR_GOALS[DayState.year_goal],"달성" if DayState.year_goal_met() else "진행 중"],17,TINT))
		return
	if not DayState.can_choose_year_goal():
		content.add_child(_label("다음 해에는 첫 활동 전에 목표를 정할 수 있어요.",16,MUTED))
		return
	for goal: String in DayState.YEAR_GOALS:
		if goal == "work" and DayState.age < DayState.ANNUAL.work.age:
			continue
		content.add_child(_button(DayState.YEAR_GOALS[goal],_set_goal.bind(goal)))

func _set_goal(goal: String) -> void:
	if DayState.choose_year_goal(goal):
		_render_from_top()

func _open_housing() -> void:
	_plan = "housing"
	_activity_result = ""
	_render_from_top()

func _housing_panel(content: VBoxContainer) -> void:
	content.add_child(_label("우리 집 · %s" % DayState.home_name(),22,TINT))
	content.add_child(_label("현재 보증금 %s · 월세 %s" % [
		_won(DayState.home_deposit()),_won(DayState.annual_rent() / 12)],16))
	content.add_child(_label("이사에는 행동력 1점이 듭니다. 이전 보증금은 돌려받고 월세는 연말에 정산합니다.",15,MUTED))
	for id: String in DayState.HOMES:
		if id == "support" and DayState.housing != id:
			continue
		var home: Dictionary = DayState.HOMES[id]
		var caption := "%s\n보증금 %s · 월세 %s" % [home.name,_won(home.deposit),_won(home.rent)]
		var button := _button(caption,_move_home.bind(id))
		button.disabled = not DayState.can_move_home(id)
		content.add_child(button)

func _move_home(id: String) -> void:
	if DayState.move_home(id):
		_feedback("이사",1,"새 주소 · %s" % DayState.home_name())

func _money_panel(content: VBoxContainer) -> void:
	var account := PanelContainer.new()
	account.add_theme_stylebox_override("panel",_box(PAPER,LINE,16))
	var balances := GridContainer.new()
	balances.columns = 2
	balances.add_theme_constant_override("h_separation",16)
	balances.add_theme_constant_override("v_separation",12)
	for item in [["현금",DayState.cash],["예금",DayState.savings],
			["대출 잔액",DayState.debt],["순자산",DayState.net_assets()]]:
		var line := VBoxContainer.new()
		line.size_flags_horizontal = SIZE_EXPAND_FILL
		line.add_theme_constant_override("separation",0)
		line.add_child(_label(item[0],14,MUTED))
		line.add_child(_label(_won(item[1]),20))
		balances.add_child(line)
	account.add_child(balances)
	content.add_child(account)
	if not DayState.ledger.is_empty():
		content.add_child(_label("최근 거래",20))
	for index in range(maxi(0,DayState.ledger.size()-3),DayState.ledger.size()):
		var row: Dictionary = DayState.ledger[index]
		var transaction := HBoxContainer.new()
		var description := _label("%d년 · %s" % [int(row.year),row.label],15,MUTED)
		description.size_flags_horizontal = SIZE_EXPAND_FILL
		transaction.add_child(description)
		var amount := _label(_won(int(row.amount)),15)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		transaction.add_child(amount)
		content.add_child(transaction)
	content.add_child(_label("모의 투자",20))
	content.add_child(_label("투자 금액을 고르세요. 행동력 1점이 들고, 결과는 장부에 남습니다.",15,MUTED))
	var investments := HBoxContainer.new()
	for percent: int in DayState.INVEST_FRACTIONS:
		var button := _button("%d%%\n%s" % [percent,_won(DayState.investment_stake(percent))],_invest.bind(percent))
		button.disabled = not DayState.can_invest()
		investments.add_child(button)
	content.add_child(investments)
	content.add_child(_nav_button("상세보기",_show_investment_detail))
	content.add_child(HSeparator.new())
	content.add_child(_label("예금과 대출",20))
	content.add_child(_label("예금 이자 연 2% · 대출 이자 연 6%",15,MUTED))
	var bank := GridContainer.new()
	bank.columns = 2
	bank.add_theme_constant_override("h_separation",8)
	bank.add_theme_constant_override("v_separation",8)
	var labels := {"deposit":"현금 25% 예금","withdraw":"예금 해지","borrow":"생활자금 대출","repay":"대출 상환"}
	for action: String in labels:
		var amount: int = DayState.bank_amount(action)
		var caption: String = labels[action]
		if amount > 0:
			caption += "\n" + _won(amount)
		var button := _button(caption,_bank.bind(action,labels[action]))
		button.disabled = amount == 0
		bank.add_child(button)
	content.add_child(bank)

func _bank(action: String, label: String) -> void:
	var before: int = DayState.cash
	if DayState.banking(action):
		_activity_result = "%s · %s" % [label,_cash_delta(DayState.cash-before)]
		_render_from_top()

func _invest(percent: int) -> void:
	var before: int = DayState.cash
	if DayState.invest(percent):
		_feedback("모의 투자",1,_cash_delta(DayState.cash-before))

func _show_investment_detail() -> void:
	_investment_detail.dialog_text = "현재 수익 확률 %d%%" % roundi(DayState.investment_probability()*100)
	_investment_detail.popup_centered()

func _public_goals(content: VBoxContainer) -> void:
	if DayState.age < 25:
		return
	content.add_child(_label("지역 활동과 공직",18,TINT))
	if DayState.public_role < 3:
		var stage: int = DayState.public_role
		var target: String = DayState.PUBLIC_ROLES[stage+1]
		content.add_child(_label("%s 출마 · 만 %d세부터 · 지역 활동 %d회 필요" % [
			target,DayState.PUBLIC_AGE[stage],DayState.PUBLIC_SERVICE[stage]
		],15,MUTED))
		var vote := _button("%s 선거에 출마 · 행동력 2점" % target,func() -> void:
			if DayState.run_for_office():
				_render()
		)
		vote.disabled = not DayState.can_run_for_office()
		content.add_child(vote)
	else:
		content.add_child(_label("대통령에 당선됐다.",17,TINT))
	if not DayState.career_result.is_empty():
		content.add_child(_label(DayState.career_result,16))

func _business_goals(content: VBoxContainer) -> void:
	content.add_child(_label("창업",18,TINT))
	var level: int = DayState.business_level
	if DayState.route == "founder" and level == 0:
		var reason: String = DayState.contract_status()
		var contract := _button("소개받은 주문 맡기 · 순수입 5만 원",func() -> void:
			if DayState.take_small_contract():
				_render_from_top()
		)
		contract.disabled = reason != "" or "business" in DayState.annual_done
		content.add_child(contract)
		if reason != "" and not DayState.resolved:
			content.add_child(_label(reason,14,MUTED))
	if level < 4 and DayState.age >= DayState.business_start_age():
		content.add_child(_label("%s · 근로 10회 · 흑자 %d년 · 준비비 %s" % [
			DayState.BUSINESS_LEVELS[level+1],DayState.BUSINESS_WINS[level],_won(DayState.BUSINESS_COST[level])
		],15,MUTED))
		var expand := _button("사업 시작하기" if level == 0 else "사업 확장하기",func() -> void:
			if DayState.expand_business():
				_render()
		)
		expand.disabled = not DayState.can_expand_business()
		content.add_child(expand)
	if level > 0:
		var operate := _button("올해 사업 운영 · 행동력 2점",func() -> void:
			if DayState.operate_business():
				_render()
		)
		operate.disabled = DayState.resolved or DayState.energy < 2 or "business" in DayState.annual_done
		content.add_child(operate)
	if not DayState.career_result.is_empty():
		content.add_child(_label(DayState.career_result,16))

func _show_scene_art() -> bool:
	if DayState.life_ended:
		return false
	if DayState.place == "avatar":
		return true
	if DayState.place in ["gear","journal","bank","tarot","relationships"]:
		return false
	if DayState.is_oracle_age():
		return DayState.age == 21 and DayState.door_seen and DayState.place == "room"
	return DayState.age <= 4 or (DayState.place == "school" and DayState.age in [17,18])

func _open_neighborhood() -> void:
	get_tree().change_scene_to_file("res://scenes/neighborhood.tscn")

func _build_footer() -> void:
	if DayState.age >= 5 and _plan in ["","review"] and DayState.place in ["school","room"] and not DayState.life_ended and not (DayState.age == 21 and DayState.door_seen):
		_footer_content.add_child(LifeTheme.year_actions(_open_year_activity,_action_height()))
	var year_place: String = DayState.year_location()
	var entries := [
		["map","동네 지도",_open_neighborhood,false],
		["life","생애",_select_location.bind(year_place),_plan == "" and DayState.place in ["school","room",year_place]],
		["network","인연",_select_location.bind("relationships"),DayState.place == "relationships"],
		["journal","일기장",_select_location.bind("journal"),DayState.place == "journal" and _plan == ""],
		["items","아이템",_select_location.bind("gear"),DayState.place == "gear"],
	]
	_footer.add_child(LifeTheme.navigation(entries,_action_height()))
	_footer.show()

func _relationships(content: VBoxContainer) -> void:
	var family := VBoxContainer.new()
	family.add_theme_constant_override("separation",4)
	family.add_child(_label("가족",22))
	family.add_child(_label(DayState.home_name(),16,MUTED))
	content.add_child(family)
	if DayState.age < 5:
		return
	content.add_child(HSeparator.new())
	var friends := VBoxContainer.new()
	friends.add_theme_constant_override("separation",8)
	content.add_child(friends)
	friends.add_child(_label("지윤과 학교 친구들",22))
	friends.add_child(_label("연락 %d회 · %s" % [int(DayState.annual_counts.get("friend",0)),
		"올해 연락함" if "friend" in DayState.annual_done else "올해 연락 전"],16,MUTED))
	if not DayState.resolved and "friend" not in DayState.annual_done:
		friends.add_child(_button("친구에게 연락하기",_open_year_activity.bind("school","friend"),true))
	if DayState.age >= 15:
		content.add_child(HSeparator.new())
		var meetings := VBoxContainer.new()
		meetings.add_theme_constant_override("separation",8)
		content.add_child(meetings)
		meetings.add_child(_label("동네 모임",22))
		meetings.add_child(_label("참여 %d회" % int(DayState.annual_counts.get("network",0)),16,MUTED))
		if not DayState.resolved and "network" not in DayState.annual_done:
			meetings.add_child(_button("모임 알아보기",_open_year_activity.bind("journal","network")))

func _update_turn_visibility() -> void:
	_turn_panel.visible = _footer_content.get_child_count() > 0

func _open_year_activity(location: String, activity: String) -> void:
	_reset_activity_panel()
	_plan = activity
	DayState.select_location(location)
	_render_from_top()

func _show_start_menu() -> void:
	var heading := HBoxContainer.new()
	var title := _label("타로 인생기",36)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_settings_button())
	section.add_child(heading)
	section.add_child(HSeparator.new())
	section.add_child(_label("생애 %d · %d년" % [DayState.active_slot+1,DayState.BIRTH_YEAR+DayState.age],18,MUTED))
	section.add_child(_button("%s세 이어하기" % DayState.age,_resume_life,true))
	section.add_child(_button("0세부터 시작",_start_from_birth))

func _start_from_birth() -> void:
	if not DayState.start_over():
		section.add_child(_label("이전 저장을 보관할 수 없어요. 이어하기는 이용할 수 있어요.",16,MUTED))
		return
	_reset_activity_panel()
	_render()

func _resume_life() -> void:
	DayState.awaiting_resume_choice = false
	_render()

func _avatar(content: VBoxContainer) -> void:
	content.add_child(_label("내 얼굴로 사는 생애",20))
	if not GameService.portrait_setup_done and DayState.age == 0:
		_portrait_onboarding(content)
	if not GameService.portrait_status.is_empty():
		content.add_child(_label(GameService.portrait_status,16,TINT))
	if GameService.portrait_sheet != null:
		_portrait_gallery(content)
	content.add_child(_button("생애로 돌아가기",_select_location.bind(DayState.year_location())))

func _portrait_onboarding(content: VBoxContainer) -> void:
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

func _portrait_gallery(content: VBoxContainer) -> void:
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
	if DayState.age <= 1:
		var family := {"budgeted":"부모님은 월급날마다 다음 달 지출을 나누어 적었다.","steady":"부모님은 주말이면 집 앞 시장에서 장을 봤다.","comfortable":"부모님은 필요한 생활비를 마련하고 조금씩 저축했다."}
		content.add_child(_label("부모님과 동네 아파트에서 생애를 시작했다. "+family.get(DayState.family_profile,""),18))
		if DayState.age == 0 and not GameService.portrait_setup_done:
			content.add_child(_button("본인 사진 사용하기",_select_location.bind("avatar")))
	elif DayState.age == 2:
		_childhood_support_scene(content)
	elif DayState.age == 5 and DayState.childhood_support != "":
		_childhood_reward(content)
	elif DayState.age == 8:
		_crisis_scene(content)
	elif DayState.age == 42:
		_relocation_scene(content)
	elif DayState.age == 10:
		content.add_child(_label("2000년, 달라진 동네",25))
		content.add_child(_life_scene())
		content.add_child(_label("도서관 창에 컴퓨터 교실 안내문이 붙었다. 타로집은 골목 끝에 그대로 있었다.",17))
		content.add_child(_button("2000년 동네 둘러보기",_open_neighborhood))
		content.add_child(_label("다음 인생운은 11세에 열린다.",17,TINT))
	else:
		var story: String = CHILDHOOD_MEMORIES.get(DayState.age,"가족의 목소리와 창가의 빛이 오늘의 기억이 됐다.")
		if DayState.age >= 5:
			story = LifeDialogue.memory_for_age(DayState.age,DayState.fate_seed)
		if DayState.childhood_support != "" and DayState.age in [3,4]:
			story = str(LifeDialogue.CARE_MEMORIES[DayState.childhood_support][DayState.age-3])
		if DayState.LATER_DECADES.has(DayState.age-1):
			story = "%d년 %s" % [DayState.BIRTH_YEAR+DayState.age,DayState.LATER_DECADES[DayState.age-1][1]]
		content.add_child(_label(story,17,MUTED))
		if DayState.LATER_DECADES.has(DayState.age-1):
			if "fate_opportunity" in DayState.annual_done:
				var gains := {
					52:"현장훈련 수료 · 정규 근무 자격",
					62:"주민 수업 첫날 · 활동비 30만 원 · 인연 +2",
					72:"동네 돌봄 모임 합류 · 인연 +3 · 스트레스 완화",
					82:"식사·이동 지원 확정 · 생활비 20만 원",
				}
				content.add_child(_label(gains.get(DayState.age,"신탁에서 본 기회를 잡았다"),22,TINT))
			elif DayState.place != "room":
				content.add_child(_button("집에서 제안 확인하기",_select_location.bind("room"),true))
			else:
				var late_choice := _button(DayState.LATER_DECADES[DayState.age-1][2],_accept_late_opportunity,true)
				late_choice.disabled = DayState.energy < 1
				content.add_child(late_choice)
				content.add_child(_label("행동력 1점",15,MUTED))
	if DayState.age == 15 and not DayState.fate_preparation.is_empty():
		_fate_checkpoint(content)
	if DayState.judge_demo and DayState.age == 2:
		var jump := _button("21세 이삿날 · 시연용 체크포인트",_jump_for_judging.bind(DayState.stage_judge_door),true)
		jump.disabled = DayState.childhood_support.is_empty()
		_footer_content.add_child(jump)
		return
	var next := _button("%s세로 가기" % (DayState.age+1),_advance_memory,true)
	next.disabled = (DayState.age == 0 and GameService.portrait_busy) or (DayState.age == 2 and DayState.childhood_support == "") or DayState.awaiting_relocation_choice()
	if DayState.can_advance_to_next_story():
		var controls := HBoxContainer.new()
		controls.add_theme_constant_override("separation",8)
		controls.add_child(next)
		var chapter_age: int = DayState.next_story_age()
		var chapter := _button("%d세 · %s" % [chapter_age,DayState.STORY_CAPTIONS[chapter_age]],_advance_to_next_story)
		chapter.tooltip_text = "중간 해는 연말 정산을 진행합니다."
		controls.add_child(chapter)
		_footer_content.add_child(controls)
	else:
		_footer_content.add_child(next)

func _childhood_reward(content: VBoxContainer) -> void:
	var id: String = DayState.childhood_support
	var plan: Dictionary = DayState.CHILDHOOD_SUPPORT[id]
	content.add_child(_label("세 해 뒤, 돌봄이 남긴 것",25))
	var reward := _label("",32,TINT)
	content.add_child(reward)
	content.add_child(_label(str(plan.event),17))
	content.add_child(_life_scene())
	var data := {
		"growth":["지능",2,false],
		"bonds":["인연",4,false],
		"change":["체력",2,false],
		"wealth":["가족 저축",180000,true],
		"family":["가족 지원금",60000,true],
	}
	var effect: Array = data[id]
	var show_amount := func(value: float) -> void:
		reward.text = "%s +%s" % [effect[0],_won(roundi(value)) if effect[2] else str(roundi(value))]
	if _showed_childhood_reward:
		show_amount.call(effect[1])
	else:
		_showed_childhood_reward = true
		show_amount.call(0.0)
		reward.create_tween().tween_method(show_amount,0.0,float(effect[1]),0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _relocation_scene(content: VBoxContainer) -> void:
	content.add_child(_label("정비 구역에서 마지막으로 온 편지",24))
	content.add_child(_label(DayState.LATER_DECADES[41][1],17,MUTED))
	if DayState.place != "room":
		content.add_child(_button("집에서 이주 제안 열기",_select_location.bind("room"),true))
		return
	var result: Dictionary = DayState.relocation_outcome()
	var moved: bool = "fate_opportunity" in DayState.annual_done
	if moved or not result.is_empty():
		var address := _label("새 주소 · %s" % result.get("after",DayState.home_name()) if moved else "남기로 한 곳 · %s" % result.after,29,TINT)
		content.add_child(address)
		if moved and not result.is_empty():
			content.add_child(_label("%s에서 옮겼다 · 돌려받은 보증금 %s" % [result.before,_won(result.returned)],17))
		if _reveal_relocation:
			_reveal_relocation = false
			address.modulate.a = 0.0
			address.create_tween().tween_property(address,"modulate:a",1.0,0.36)
		return
	content.add_child(_label("현재 거처 · %s · 월세 %s" % [DayState.home_name(),_won(DayState.annual_rent()/12)],18))
	var offer: Dictionary = DayState.HOMES.support
	content.add_child(_label("제안 · %s · 보증금 %s · 월세 %s" % [offer.name,_won(offer.deposit),_won(offer.rent)],18,TINT))
	var move := _button("임대주택으로 이사 · 행동력 1점",_accept_late_opportunity,true)
	move.disabled = DayState.energy < 1 or DayState.resolved
	content.add_child(move)
	content.add_child(_button("지금 사는 곳에 남기",_keep_current_home))

func _crisis_scene(content: VBoxContainer) -> void:
	content.add_child(_label("1998년 · 외환위기 이후",25))
	content.add_child(_label("저녁상 한쪽에 급여봉투와 장보기 영수증이 놓여 있었다. 아빠 수당이 줄어 다음 달 살림을 다시 짜기로 했다.",17))
	content.add_child(_life_scene())
	if DayState.crisis_habit == "budget":
		content.add_child(_label("엄마는 장 볼 돈을 봉투에 나눠 담았다. 나는 봉투마다 금액을 적었다.",17))
		content.add_child(_label("18세의 준비 · 현장실습 준비금 10만 원 추가",17,TINT))
	elif DayState.crisis_habit == "library":
		content.add_child(_label("학교 준비물은 그대로 샀다. 읽고 싶던 책은 사서 선생님에게 부탁해 빌렸다.",17))
		content.add_child(_label("18세의 준비 · 전공·장학금 준비에 행동력 1점 절약",17,TINT))
	else:
		content.add_child(_button("부모님과 장보기 목록 적기",_remember_crisis.bind("budget")))
		content.add_child(_button("동네 도서관에서 책 빌리기",_remember_crisis.bind("library")))

func _childhood_support_scene(content: VBoxContainer) -> void:
	if DayState.birth_oracle:
		content.add_child(_label("첫해는 부모님과 동네 아파트에서 보냈다.",16,MUTED))
	content.add_child(_label("1992년 6월 3일, 부모님 근무 시간이 겹쳤다. 그 시간에 나를 누가 돌볼지 정해야 했다.",17))
	if DayState.childhood_support != "":
		var plan: Dictionary = DayState.CHILDHOOD_SUPPORT[DayState.childhood_support]
		content.add_child(_label(plan.event,17))
		content.add_child(_label(plan.result,16,TINT))
		return
	var omen: String = DayState.childhood_omen()
	var offers := [omen,"family"] if omen != "" else ["family"]
	content.add_child(_label("한 번 고르면 기록에 남습니다.",15,MUTED))
	for id: String in offers:
		var plan: Dictionary = DayState.CHILDHOOD_SUPPORT[id]
		var source := "신탁 · " if id == omen else ""
		content.add_child(_button("%s\n%s%s" % [plan.choice,source,plan.result],_choose_childhood_support.bind(id)))
		if id == omen and DayState.birth_support_limit() > 0:
			content.add_child(_label("이 돌봄을 고르면 21세 회사 기숙사 첫 생활비 최대 %s 지원" % _won(DayState.birth_support_limit()),16,TINT))
	content.add_child(_life_scene())

func _choose_childhood_support(id: String) -> void:
	if DayState.choose_childhood_support(id):
		_render()

func _remember_crisis(habit: String) -> void:
	if DayState.choose_crisis_memory(habit):
		_render()

func _advance_memory() -> void:
	if DayState.age == 0 and not GameService.portrait_busy:
		GameService.complete_portrait_setup()
	if DayState.finish_prologue():
		_reset_activity_panel()
		_render_from_top()

func _advance_to_next_story() -> void:
	if DayState.advance_to_next_story():
		_reset_activity_panel()
		_render_from_top()

func _life_timeline(content: VBoxContainer, limit := 6) -> void:
	var records: Array[Dictionary] = DayState.life_chapters()
	if records.is_empty():
		return
	content.add_child(_label("남긴 장면",23))
	for index in range(maxi(0,records.size()-limit),records.size()):
		var record: Dictionary = records[index]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",12)
		var date := _label("%d세" % int(record.age),16,TINT)
		date.custom_minimum_size.x = 52
		date.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(date)
		var caption := VBoxContainer.new()
		caption.add_theme_constant_override("separation",4)
		caption.size_flags_horizontal = SIZE_EXPAND_FILL
		caption.add_child(_label(str(record.title),18))
		caption.add_child(_label(str(record.detail),16,MUTED))
		row.add_child(caption)
		content.add_child(row)

func _accept_late_opportunity() -> void:
	if DayState.accept_late_opportunity():
		_reveal_relocation = DayState.age == 42
		_render_from_top()

func _keep_current_home() -> void:
	if DayState.decline_relocation():
		_reveal_relocation = true
		_render_from_top()

func _fate_checkpoint(content: VBoxContainer) -> void:
	content.add_child(_label("같은 토요일에 들어온 두 가지 제안",20))
	var track: String = DayState.fate_preparation.topic
	match str(DayState.fate_preparation.get("checkpoint","")):
		"prepare":
			content.add_child(_label("신탁에서 기다리던 기회를 한 단계 준비했다.",16,TINT))
			return
		"cash":
			content.add_child(_label("주말 일손을 돕고 올해 쓸 돈을 남겼다.",16,TINT))
			return
	content.add_child(_label("행동력 1점으로 진로를 준비하거나 이번 주 받을 돈을 택할 수 있다.",16,MUTED))
	var prep := _button(str(DayState.FATE_CHECKPOINT[track])+" · 신탁 준비 +1",_choose_fate_checkpoint.bind("prepare"))
	var paid := _button("주말 일손 돕기 · " + _won(DayState.hourly_wage()*12),_choose_fate_checkpoint.bind("cash"))
	prep.disabled = DayState.energy < 1 or DayState.fate_progress() >= DayState.fate_goal()
	paid.disabled = DayState.energy < 1
	content.add_child(prep)
	content.add_child(paid)

func _choose_fate_checkpoint(choice_id: String) -> void:
	if DayState.choose_fate_checkpoint(choice_id):
		_render()

func _fate_preparation(content: VBoxContainer, show_title := true) -> void:
	if DayState.fate_preparation.is_empty():
		return
	var track: String = DayState.fate_preparation.topic
	var forecast: Dictionary = DayState.EARLY_FORECAST[track]
	if DayState.age > forecast.at:
		return
	var progress := "%d / %d" % [DayState.fate_progress(),DayState.fate_goal()]
	var action: String = forecast.action
	if DayState.fate_preparation.has("guide"):
		action = action.replace("2회","1회").replace("20만 원","15만 원")
		content.add_child(_label("%s 카드 · %s" % [DayState.fate_preparation.guide,
			"첫 생활비 지원 5만 원" if track == "wealth" else "준비 활동 1회 단축"],16,TINT))
	if track == "wealth":
		progress += " · 현금 " + _won(DayState.cash)
	if show_title:
		content.add_child(_label("신탁의 기회 · %s" % forecast.window,19,TINT))
	content.add_child(_label("%s · %s" % [action,progress],16,MUTED))
	if DayState.fate_ready(track):
		content.add_child(_label("준비 완료 · " + str(forecast.effect),16))

func _oracle(content: VBoxContainer) -> void:
	if DayState.age == 21 and DayState.door_seen:
		_door_scene(content)
		return
	if DayState.place != "tarot":
		content.add_child(_label("신탁",28))
		if DayState.age == 0:
			content.add_child(_button("태어난 날의 신탁으로 돌아가기",_select_location.bind("tarot"),true))
			return
		if DayState.age == 21 and DayState.resolved:
			content.add_child(_button("마지막 상자 들기",_witness_relocation,true))
			return
		content.add_child(_label("올해는 동네 타로집에서 신탁이 열린다.",18,MUTED))
		content.add_child(_button("지도에서 타로집 찾기",_open_neighborhood,true))
		return
	if DayState.topic == "":
		if DayState.age == 0:
			content.add_child(_label("첫 카드가 21세 독립 자금을 바꿉니다.",18,TINT))
		else:
			content.add_child(_label("보고 싶은 운을 골라 주세요.",18,MUTED))
		var choices := GridContainer.new()
		choices.columns = 2
		choices.add_theme_constant_override("h_separation",12)
		choices.add_theme_constant_override("v_separation",12)
		for topic in ["bonds","change","growth","wealth"]:
			choices.add_child(_oracle_choice_card(topic))
		content.add_child(choices)
		if DayState.age == 0 and not GameService.portrait_setup_done:
			content.add_child(_button("본인 사진 사용하기",_select_location.bind("avatar")))
		return
	if DayState.oracle_choice_pending():
		var progress := _label("",16,MUTED)
		progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(progress)
		var fan := TarotFan.new()
		content.add_child(fan)
		fan.deal(DayState.oracle_fan,DayState.oracle_picks,DayState.pick_oracle_card,progress,_render_from_top)
		return
	content.add_child(_label(DayState.TOPICS[DayState.topic],22))
	if DayState.age == 0 and DayState.opening_card_support() > 0:
		content.add_child(_label("첫 카드 · 21세 기숙사 지원 최대 %s" % _won(DayState.opening_card_support()),20,TINT))
		content.add_child(_label("2세에 신탁의 돌봄을 고르고, 21세에 회사 기숙사 생활비를 40만 원 이상 모으면 부족분을 지원받습니다.",16,MUTED))
	if DayState.resolved:
		content.add_child(_label("기회가 오는 때 · " + DayState.forecast_window(),22,TINT))
		content.add_child(_label(DayState.continuity_text(),17))
		if DayState.age == 11:
			_fate_preparation(content,false)
		elif DayState.age in [0,1]:
			content.add_child(_label("이번 신탁으로 열리는 선택 · " + str(DayState.CHILDHOOD_SUPPORT[DayState.topic].result),16,TINT))
	_card_row(content)
	var previous: Dictionary = DayState.prior_reading()
	if not previous.is_empty():
		var age_text := "%d세 신탁" % int(previous.age)
		content.add_child(_nav_button(age_text+(" 접기" if _show_prior_omen else " 보기"),_toggle_prior_omen))
		if _show_prior_omen:
			content.add_child(_label(str(previous.get("note","")),15,MUTED))
	if not DayState.resolved:
		content.add_child(_button("이번 신탁 읽기",_read_oracle,true))
		return
	if DayState.age == 21:
		content.add_child(_button("마지막 상자 들기",_witness_relocation,true))
	elif DayState.age == DayState.MENTOR_AGE:
		if DayState.later_event_seen:
			content.add_child(_label(DayState.LATER_EVENT,17,TINT))
			_footer_content.add_child(_button("32세로 가기",_next_year,true))
			content.add_child(_button("새 생애 시작",_restart))
		else:
			content.add_child(_button("도서관 멘토링에 가기",func() -> void:
				if DayState.witness_later_event():
					_render()
			,true))
	else:
		if DayState.age == 0 and not GameService.portrait_setup_done:
			content.add_child(_button("본인 사진 사용하기",_select_location.bind("avatar")))
		var next_label := "2세 · 돌봄 선택" if DayState.age == 0 else "%s세로 가기" % (DayState.age+1)
		var next := _button(next_label,_next_year,true)
		next.disabled = DayState.age == 0 and GameService.portrait_busy
		_footer_content.add_child(next)

func _witness_relocation() -> void:
	if DayState.witness_door():
		_select_location("room")

func _tarot_house(content: VBoxContainer) -> void:
	content.add_child(_label("타로집",30))
	var can_read: bool = DayState.can_open_tarot()
	var following: int = DayState.next_oracle_age()
	if not can_read:
		var message := "다음 신탁은 %d세에 열립니다." % following if following >= 0 else "이번 생애의 신탁을 모두 지났습니다."
		content.add_child(_label(message,17,MUTED))
	var read := _button("신탁 보기",_open_tarot,true)
	read.disabled = not can_read
	content.add_child(read)

func _open_tarot() -> void:
	if DayState.can_open_tarot():
		_plan = "oracle"
		_render_from_top()

func _oracle_choice_card(topic: String) -> Button:
	var button := _button(DayState.TOPICS[topic],_choose_topic.bind(topic))
	button.custom_minimum_size.y = 112
	button.accessibility_name = "%s · %s" % [DayState.TOPICS[topic],ORACLE_TOPICS[topic]]
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,Color.TRANSPARENT)
	var text := VBoxContainer.new()
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	text.offset_left = 16
	text.offset_top = 16
	text.offset_right = -16
	text.offset_bottom = -12
	text.add_theme_constant_override("separation",8)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := _label(DayState.TOPICS[topic],22)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_child(title)
	var preview: String = ORACLE_TOPICS[topic]
	if DayState.age in [0,1]:
		var effect_by_topic := {"growth":"배움","bonds":"인연","wealth":"가족 저축","change":"체력"}
		preview = "2세 돌봄 기회 · " + str(effect_by_topic[topic])
	var description := _label(preview,16,MUTED)
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_child(description)
	button.add_child(text)
	button.set_meta("touch_height",112)
	return button

func _oracle_journal(content: VBoxContainer, before := DayState.LAST_AGE + 1) -> void:
	content.add_child(_label("신탁 일기",20))
	var entries: Array[Dictionary] = []
	for entry: Dictionary in DayState.history:
		if entry.has("topic") and int(entry.age) < before:
			entries.append(entry)
	if entries.is_empty():
		content.add_child(_label("아직 읽은 신탁이 없어요",16,MUTED))
		return
	entries.reverse()
	journal_page = clampi(journal_page,0,entries.size()-1)
	var entry := entries[journal_page]
	var paper := PanelContainer.new()
	var inset := _box(PAPER,LINE,12)
	inset.set_content_margin_all(16)
	paper.add_theme_stylebox_override("panel",inset)
	content.add_child(paper)
	var record := VBoxContainer.new()
	record.add_theme_constant_override("separation",8)
	paper.add_child(record)
	record.add_child(_label("%d년 · %d세" % [DayState.BIRTH_YEAR + int(entry.age),int(entry.age)],16,MUTED))
	record.add_child(_label(str(DayState.TOPICS.get(entry.topic,"")),24))
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation",8)
	for title in entry.get("cards",[]):
		var id: int = DayState.ARCANA.find(title)
		if id < 0:
			continue
		var thumb := TextureRect.new()
		thumb.texture = OracleCard.artwork(id)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.custom_minimum_size.y = 104
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_child(thumb)
		var name_in_card := _label(str(title),16,TINT)
		name_in_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(name_in_card)
		cards.add_child(column)
	record.add_child(cards)
	record.add_child(_label(str(entry.get("note","")),17))
	if entries.size() == 1:
		return
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation",12)
	var back := _button("더 최근",_turn_journal_page.bind(-1))
	back.disabled = journal_page == 0
	controls.add_child(back)
	var page := _label("%d / %d" % [journal_page+1,entries.size()],14,MUTED)
	page.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.autowrap_mode = TextServer.AUTOWRAP_OFF
	page.custom_minimum_size.x = 64
	controls.add_child(page)
	var forward := _button("더 이전",_turn_journal_page.bind(1))
	forward.disabled = journal_page == entries.size()-1
	controls.add_child(forward)
	content.add_child(controls)

func _turn_journal_page(step: int) -> void:
	var previous_scroll := scroll.scroll_vertical
	journal_page += step
	_render()
	scroll.set_deferred("scroll_vertical",previous_scroll)

func _door_scene(content: VBoxContainer) -> void:
	var outcome: Dictionary = DayState.door_outcome()
	var reveal_from := _dorm_reveal_from
	_dorm_reveal_from = -1
	var got_dorm: bool = outcome.place == "회사 기숙사"
	content.add_child(_label("가족이 이사하는 날",28))
	if DayState.judge_demo:
		content.add_child(_label("시연용 체크포인트 · 시작 조건은 준비금 40만 원, 현금 15만 원",15,MUTED))
	content.add_child(_label(DayState.DOOR_EVENT,17,MUTED))
	var result := PanelContainer.new()
	var frame := _box(PAPER,LINE,12)
	frame.set_content_margin_all(16)
	result.add_theme_stylebox_override("panel",frame)
	content.add_child(result)
	var result_row := HBoxContainer.new()
	result_row.add_theme_constant_override("separation",12)
	result.add_child(result_row)
	var decision := VBoxContainer.new()
	decision.size_flags_horizontal = SIZE_EXPAND_FILL
	decision.add_theme_constant_override("separation",4)
	result_row.add_child(decision)
	var destination := _label("갈 곳 · %s" % outcome.place,24,TINT)
	decision.add_child(destination)
	var companion := _label("곁에 있는 사람 · %s" % outcome.companion,16,MUTED)
	decision.add_child(companion)
	var funding_meter: ProgressBar
	var funding_caption: Label
	if DayState.route == "owner":
		funding_caption = _label("",15,MUTED)
		decision.add_child(funding_caption)
		funding_meter = ProgressBar.new()
		funding_meter.accessibility_name = "기숙사 첫 생활비"
		funding_meter.custom_minimum_size.y = 8
		funding_meter.max_value = 60
		funding_meter.show_percentage = false
		var track := _box(LINE,Color.TRANSPARENT,4,0)
		track.set_content_margin_all(0)
		var fill := _box(TINT,Color.TRANSPARENT,4,0)
		fill.set_content_margin_all(0)
		funding_meter.add_theme_stylebox_override("background",track)
		funding_meter.add_theme_stylebox_override("fill",fill)
		funding_meter.value_changed.connect(func(amount: float) -> void:
			funding_caption.text = "첫 생활비 · %d / 60만 원" % roundi(amount)
		)
		funding_meter.value = reveal_from if reveal_from >= 0 else DayState.deposit
		funding_caption.text = "첫 생활비 · %d / 60만 원" % roundi(funding_meter.value)
		decision.add_child(funding_meter)
	if DayState.judge_demo and not DayState.judge_previous_home.is_empty():
		decision.add_child(_label("앞선 선택의 거처 · %s" % DayState.judge_previous_home,15,MUTED))
	if DayState.route == "owner" and DayState.deposit < 60:
		content.add_child(_label("회사 기숙사 첫 생활비가 %s 모자랐다." % _won((60-DayState.deposit)*10000),16,MUTED))
	elif DayState.route == "jiyun" and not DayState.workshop_ready:
		content.add_child(_label("대학 등록을 마치지 못해 이번 기숙사 배정에 들지 못했다.",16,MUTED))
	var dorm_support: int = DayState.birth_dorm_discount()
	var support_used: int = DayState.birth_dorm_support_used()
	var omen_cards: Array = DayState.birth_dorm_reading().get("cards",[])
	var omen_id: int = DayState.ARCANA.find(omen_cards[0]) if not omen_cards.is_empty() else -1
	var applied_support: Label
	if omen_id >= 0 and (support_used > 0 or (dorm_support > 0 and DayState.can_fund_dorm())):
		var memory_card := TextureRect.new()
		memory_card.texture = OracleCard.artwork(omen_id)
		memory_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		memory_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		memory_card.custom_minimum_size = Vector2(48,72)
		result_row.add_child(memory_card)
	if support_used > 0:
		var card_name := str(omen_cards[0]) if not omen_cards.is_empty() else "첫 카드"
		applied_support = _label("0세의 %s · 첫 생활비 %s 지원" % [card_name,_won(support_used)],17,TINT)
		decision.add_child(applied_support)
	elif dorm_support > 0 and DayState.can_fund_dorm():
		content.add_child(_label("0세 신탁의 돌봄 약속 · 첫 생활비 %s 지원" % _won(dorm_support),17,TINT))
	if DayState.can_fund_dorm():
		var contribution: int = DayState.dorm_top_up()
		var caption := "회사 기숙사 들어가기" if contribution == 0 else "회사 기숙사 들어가기 · 내 돈 %s" % _won(contribution)
		content.add_child(_button(caption,_fund_dorm,true))
	if DayState.can_choose_supported_home():
		content.add_child(_button("준비한 서류로 청년 임대방에 들어가기",_choose_supported_home,true))
	var story := _label(outcome.text,17)
	var door_picture := _life_scene("door_open" if got_dorm and reveal_from < 0 else "door")
	content.add_child(door_picture)
	content.add_child(story)
	if reveal_from >= 0 and got_dorm and funding_meter != null:
		var open_door := StoryStage.new()
		open_door.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		door_picture.add_child(open_door)
		open_door.build(DayState.hand,DayState.topic,"door_open")
		var revealed: Array[CanvasItem] = [destination,companion,story,open_door]
		if applied_support != null:
			revealed.append(applied_support)
		for item in revealed:
			item.modulate.a = 0.0
		var payoff := result.create_tween()
		payoff.tween_property(funding_meter,"value",60,0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		payoff.chain().tween_property(open_door,"modulate:a",1.0,0.22)
		for item in revealed:
			if item != open_door:
				payoff.parallel().tween_property(item,"modulate:a",1.0,0.22)
	if DayState.judge_demo:
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation",8)
		actions.add_child(_button("돌봄 다시 선택",_jump_for_judging.bind(DayState.rewind_judge_care)))
		actions.add_child(_button("마지막 장 · 시연",_jump_for_judging.bind(DayState.stage_judge_ending),true))
		_footer_content.add_child(actions)
	else:
		_footer_content.add_child(_button("22세로 가기",_next_year,true))
	_oracle_journal(content,21)

func _jump_for_judging(action: Callable) -> void:
	if action.call():
		_reset_activity_panel()
		_render_from_top()

func _fund_dorm() -> void:
	var previous_deposit: int = DayState.deposit
	if DayState.fund_dorm():
		_dorm_reveal_from = previous_deposit
		_render_from_top()

func _choose_supported_home() -> void:
	if DayState.choose_supported_home():
		_render_from_top()

func _render_from_top() -> void:
	_render()
	scroll.set_deferred("scroll_vertical",0)

func _choose_topic(topic: String) -> void:
	if DayState.select_topic(topic):
		selected_card=-1
		_show_prior_omen = false
		_render_from_top()

func _toggle_prior_omen() -> void:
	_show_prior_omen = not _show_prior_omen
	_render()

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
		entries.append(["현장실습","시작" if DayState.repair_practice else "미참여"])
		entries.append(["첫 달 생활비 준비","%s / 60만 원" % DayState.deposit])
		entries.append(["대학 진학 준비","등록 확정" if DayState.workshop_ready else "지원 준비" if DayState.university_eligible() else "미참여"])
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
		if entry[0] == "첫 달 생활비 준비":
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
			var letter := _button("상담 메모 받기 · 행동력 1점",_choose.bind("letter"))
			letter.disabled = DayState.energy < 1
			content.add_child(letter)
			var promise := _button("함께 상담 준비 · 행동력 2점",_choose.bind("promise"))
			promise.disabled = DayState.energy < 2
			content.add_child(promise)
			return
	if DayState.age in [18,19,20] and not DayState.resolved:
		content.add_child(_nav_button("지윤에게 말 걸기",_open_jiyun))
	if DayState.age == 18 and not DayState.resolved:
		var repair_cost: int = DayState.preparation_cost("repair")
		var repair := _button("현장실습 신청 · 행동력 %d점" % repair_cost,_prepare.bind("repair"))
		repair.tooltip_text = "실습 기회를 확보하고 첫 실습비를 모은다."
		repair.disabled = DayState.repair_practice or DayState.energy < repair_cost
		content.add_child(repair)
		var cost: int = DayState.preparation_cost("order")
		var order := _button("전공·장학금 알아보기 · 행동력 %d점" % cost,_prepare.bind("order"))
		order.tooltip_text = "모집 요강과 장학금 조건을 미리 확인한다."
		order.disabled = DayState.shared_order or DayState.energy < cost
		content.add_child(order)
	content.add_child(_button("내 방으로 가기",_select_location.bind("room"),true))

func _prepare(action: String) -> void:
	if DayState.prepare(action):
		_render()

func _gym(content: VBoxContainer) -> void:
	content.add_child(_label("운동장",22))
	content.add_child(_label("올해 운동 %d / %d회 · 체력 %d" % [DayState.workouts_year,DayState.MAX_WORKOUTS_PER_YEAR,DayState.training_total],17))
	if DayState.capacity < DayState.MAX_ENERGY:
		var meter := ProgressBar.new()
		meter.max_value = DayState.TRAINING_FOR_CAPACITY
		meter.value = DayState.training_progress
		meter.show_percentage = false
		meter.custom_minimum_size.y = 8
		content.add_child(meter)
		content.add_child(_label("한도까지 %d / %d회 · 채우면 다음 해 행동력 +1" % [mini(DayState.training_progress,DayState.TRAINING_FOR_CAPACITY),DayState.TRAINING_FOR_CAPACITY],15,MUTED))
	var exercise := _button("운동하기 · 행동력 1점",_train,true)
	exercise.disabled = not DayState.can_train()
	content.add_child(exercise)

func _annual_menu(content: VBoxContainer, only := "") -> void:
	if DayState.age < 5 or _plan == "review" or (DayState.resolved and only == ""):
		return
	var activities: Container
	if only == "":
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",8)
		grid.add_theme_constant_override("v_separation",8)
		activities = grid
	else:
		activities = VBoxContainer.new()
	for id in DayState.ANNUAL:
		var action: Dictionary = DayState.ANNUAL[id]
		var included: bool = only == "" or id == only or (only == "leisure" and id in ["home","style","trip"])
		if DayState.age < action.age or DayState.place != action.place or not included:
			continue
		var caption := "%s\n행동력 %d점" % [action.name,action.cost]
		if id == "rest":
			caption = "%s · 스트레스 −%d" % [action.name,mini(DayState.stress,absi(int(DayState.ACTIVITY_STRESS.rest)))]
		if DayState.ACTIVITY_EXPENSE.has(id):
			caption += " · " + _won(int(DayState.ACTIVITY_EXPENSE[id]))
		if id == "work" and id not in DayState.annual_done:
			var earnings := _won(DayState.gross_work_pay())
			caption = "근무 기록 · %s 세전\n행동력 2점" % earnings if DayState.is_employed() else "아르바이트 · %s\n행동력 2점" % earnings
		var status: String = DayState.annual_activity_status(id)
		if status != "":
			caption = "%s\n%s" % [action.name,status]
		var button := _button(caption,_do_annual.bind(id),only != "" and DayState.can_do_annual(id))
		button.disabled = not DayState.can_do_annual(id)
		activities.add_child(button)
	if activities.get_child_count() == 0:
		activities.free()
		return
	if only == "":
		content.add_child(_label("올해 할 수 있는 일",17,TINT))
	content.add_child(activities)

func _do_annual(action: String) -> void:
	var before: int = DayState.cash
	var previous_stress: int = DayState.stress
	var previous_network: int = DayState.network_points
	var previous_presentation: int = DayState.presentation
	if DayState.do_annual(action):
		var activity: Dictionary = DayState.ANNUAL[action]
		var result := "누적 %d회" % int(DayState.annual_counts[action])
		if action == "work":
			result = _cash_delta(DayState.cash-before)
		elif action == "study":
			result = "지능 +1 · 현재 %d" % DayState.intelligence()
		elif DayState.cash != before:
			result = _cash_delta(DayState.cash-before)
		if DayState.network_points != previous_network:
			result += " · 인연 +%d" % (DayState.network_points-previous_network)
		if DayState.presentation != previous_presentation:
			result += " · 자기관리 +%d" % (DayState.presentation-previous_presentation)
		if DayState.stress != previous_stress:
			result += " · 스트레스 %d → %d" % [previous_stress,DayState.stress]
		if not DayState.fate_preparation.is_empty():
			var track: String = DayState.fate_preparation.topic
			var forecast: Dictionary = DayState.EARLY_FORECAST[track]
			if action == forecast.counter and DayState.age <= forecast.at:
				var status := " · 준비 완료" if DayState.fate_ready(track) else ""
				result += "\n신탁 준비 %d / %d%s" % [DayState.fate_progress(),DayState.fate_goal(),status]
		_feedback(activity.name,activity.cost,result)

func _cash_delta(amount: int) -> String:
	return "현금 %s%s" % ["+" if amount > 0 else "",_won(amount)]

func _feedback(activity: String, cost: int, result: String) -> void:
	_activity_result = "%s · 행동력 −%d\n%s" % [activity,cost,result] if cost > 0 else "%s\n%s" % [activity,result]
	_render_from_top()

func _reset_activity_panel() -> void:
	_plan = ""
	_activity_result = ""
	_show_prior_omen = false

func _gear(content: VBoxContainer) -> void:
	_loadout(content)
	content.add_child(HSeparator.new())
	_collection(content)

func _loadout(content: VBoxContainer) -> void:
	content.add_child(_label("장착 장비",23))
	var rack := HBoxContainer.new()
	rack.add_theme_constant_override("separation",8)
	var portrait := TextureRect.new()
	var personal := GameService.portrait_for(DayState.age)
	portrait.texture = personal if personal != null else _default_portrait(DayState.age)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(70,182)
	rack.add_child(portrait)

	var slots := GridContainer.new()
	slots.columns = 5
	slots.size_flags_horizontal = SIZE_EXPAND_FILL
	slots.add_theme_constant_override("h_separation",8)
	slots.add_theme_constant_override("v_separation",8)
	rack.add_child(slots)
	for slot in Catalog.GEAR_SLOTS:
		var relic_id := int(DayState.equipped_relics.get(slot,-1))
		var relic_art: Texture2D = Catalog.relic_art(relic_id) if relic_id >= 0 else null
		var relic_status: String = Catalog.item(relic_id).relic if relic_id >= 0 else "비어 있음"
		slots.add_child(_loadout_slot(Catalog.GEAR_SLOTS[slot],relic_art,relic_status,relic_id >= 0))
	content.add_child(rack)

func _loadout_slot(caption: String, texture: Texture2D, status: String, active: bool) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.size_flags_horizontal = SIZE_EXPAND_FILL
	slot.tooltip_text = status
	slot.accessibility_name = "%s · %s" % [caption,status]
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#29221e") if active else Color("#1e1b19")
	style.border_color = TINT if active else Color("#514339")
	style.set_border_width_all(2 if active else 1)
	style.set_corner_radius_all(8)
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	style.content_margin_left = 5
	style.content_margin_right = 5
	slot.add_theme_stylebox_override("panel",style)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",5)
	slot.add_child(column)
	var title := _label(caption,15,TINT if active else MUTED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var item := TextureRect.new()
	item.texture = texture
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.custom_minimum_size.y = 47
	if not active:
		item.modulate.a = 0.55
	column.add_child(item)
	var state := _label("장착" if active else "비어 있음",12,INK if active else MUTED)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(state)
	return slot

func _collection(content: VBoxContainer) -> void:
	var total := Catalog.GROUPS.size()*5
	var view_buttons := HBoxContainer.new()
	view_buttons.add_theme_constant_override("separation",8)
	for view in [false,true]:
		var tab := _button("아이템" if view else "업적",func() -> void:
			show_relics = view
			_render()
		,view == show_relics)
		view_buttons.add_child(tab)
	content.add_child(view_buttons)
	if show_relics:
		var slot_filter := OptionButton.new()
		for title in Catalog.GEAR_SLOTS.values():
			slot_filter.add_item(title)
		slot_filter.select(gear_filter)
		slot_filter.custom_minimum_size.y = _action_height()
		slot_filter.accessibility_name = "장착 부위"
		slot_filter.item_selected.connect(func(index: int) -> void:
			gear_filter = index
			_render()
		)
		content.add_child(slot_filter)
		var part_size := Catalog.GEAR_SLOTS.size()
		var acquired := 0
		for id in range(gear_filter,total,part_size):
			acquired += int(DayState.gear_item_unlocked(id))
		content.add_child(_label("%d / %d 획득" % [acquired,total / part_size],16,MUTED))
		for id in range(gear_filter,total,part_size):
			_collection_entry(content,Catalog.item(id))
		return

	var unlocked := 0
	for id in range(total):
		var entry := Catalog.item(id)
		if int(DayState.catalog_counts.get(entry.metric,0)) >= int(entry.target):
			unlocked += 1

	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation",8)
	content.add_child(filters)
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
	difficulties.accessibility_name = "난이도"
	filters.add_child(difficulties)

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
	categories.size_flags_horizontal = SIZE_EXPAND_FILL
	categories.accessibility_name = "업적 및 아이템 분류"
	filters.add_child(categories)
	content.add_child(_label("%d / %d 달성" % [unlocked,total],16,MUTED))
	for step in range(5):
		if step > 0:
			content.add_child(HSeparator.new())
		_collection_entry(content,Catalog.item(collection_group*5 + step))

func _collection_entry(content: VBoxContainer, entry: Dictionary) -> void:
	var current := int(DayState.catalog_counts.get(entry.metric,0))
	var unlocked: bool = DayState.gear_item_unlocked(entry.id) if show_relics else current >= int(entry.target)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation",4)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(_relic_icon(entry.id,show_relics))
	row.add_child(details)
	var name_text: String = entry.relic if show_relics else entry.achievement
	details.add_child(_label(name_text,18))
	var caption := "%d / %d%s" % [mini(current,int(entry.target)),entry.target,entry.unit]
	if show_relics and entry.id == Catalog.COAT_ID:
		details.add_child(_label("첫 실패 또는 20세 후일담 · 신탁에서 카드 교환 1회",14,MUTED))
	else:
		details.add_child(_label(caption,14,MUTED))
	if not show_relics:
		details.add_child(_label("보상 · %s" % entry.relic,15,MUTED))
	else:
		var slot := Catalog.gear_slot(entry.id)
		if unlocked:
			var equipped := int(DayState.equipped_relics.get(slot,-1))
			var action := "장착 해제" if equipped == entry.id else "%s에 %s" % [Catalog.GEAR_SLOTS[slot],"교체 장착" if equipped >= 0 else "장착"]
			var wear := _button(action,_equip_relic.bind(entry.id))
			wear.disabled = not DayState.can_equip()
			details.add_child(wear)
		else:
			details.add_child(_label(Catalog.GEAR_SLOTS[slot],14,MUTED))
	content.add_child(row)

func _relic_icon(id: int, illustration: bool) -> TextureRect:
	var stamp := TextureRect.new()
	stamp.texture = Catalog.relic_art(id) if illustration else Catalog.seal(id)
	stamp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stamp.custom_minimum_size = Vector2(54,54)
	stamp.size_flags_vertical = SIZE_SHRINK_BEGIN
	return stamp

func _equip_relic(id: int) -> void:
	if DayState.toggle_relic(id):
		_render()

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
	var id: int = DayState.hand[index]
	card_dialog.title = "%s · %s" % [OracleCard.number(id),DayState.ARCANA[id]]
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
					content.add_child(_label("부모님과 지내며 어떤 진로를 준비할까?",20))
					content.add_child(_button("대학 진학 준비",_choose_career.bind("jiyun")))
					content.add_child(_button("회사 취업 준비",_choose_career.bind("owner")))
					content.add_child(_button("창업 준비",_choose_career.bind("founder")))
					return
			20:
				if DayState.route == "jiyun" and not DayState.university_eligible():
					content.add_child(_label("아직 지원할 전공과 장학금을 조사하지 못했다. 다음 모집 일정을 알아볼 수 있다.",16,MUTED))
				elif DayState.route != "":
					var cost: int = DayState.career_action_cost()
					var work := "회사 면접 보기"
					var reason := ""
					if DayState.route == "jiyun":
						work = "대학 등록하기"
						if not DayState.shared_order:
							content.add_child(_label("연락을 이어 온 지윤이 접수에 필요한 서류를 알려 줬다. 등록할 수 있게 됐다.",16,TINT))
					elif DayState.route == "founder":
						work = "소개받은 첫 주문 맡기"
						reason = DayState.contract_status()
						content.add_child(_label("인연 4 · 재료비 3만 원 · 주문 대금 8만 원",16,MUTED))
						if reason != "":
							content.add_child(_label(reason,15,TINT))
					var action := _button("%s · 행동력 %d점" % [work,cost],func() -> void:
						if DayState.finish_preparation():
							_render()
					,true)
					action.disabled = DayState.energy < cost or reason != ""
					content.add_child(action)
					content.add_child(_button("오늘 일은 쉬고 기록 남기기",_reveal))
					return
		content.add_child(_button("올해의 기록 남기기",_reveal,true))
		return
	match DayState.age:
		17:
			content.add_child(_label("지윤과 진로 상담 시간에 맞춰 안내문을 챙겼다." if DayState.success else "오늘 상담 시간을 놓쳤다. 지윤과 내일 다시 가기로 했다.",17))
			if DayState.coat_unlocked and not DayState.success:
				content.add_child(_label("아이템함에 기워 붙인 외투가 들어왔다.",15,TINT))
		19:
			var career: String = DayState.CAREER_NAMES[DayState.route]
			content.add_child(_label(career + "를 선택했다." if DayState.route == "jiyun" else career + "을 선택했다.",17))
		20:
			if DayState.route == "founder" and DayState.has_first_contract():
				content.add_child(_label(DayState.career_result,17,TINT))
			else:
				content.add_child(_label("입학 확정 · 기숙사 신청" if DayState.workshop_ready else "입사 확정 · 기숙사 신청" if DayState.deposit >= 60 else "부모님과 함께 이사 준비를 이어 간다.",17,TINT))
	_footer_content.add_child(_button("%s세 시작" % (DayState.age+1),_next_year,true))

func _select_location(location: String) -> void:
	_reset_activity_panel()
	DayState.select_location(location)
	_render()
	scroll.set_deferred("scroll_vertical",0)

func _settings_button() -> Button:
	return _nav_button("설정",_open_settings)

func _nav_button(caption: String, callback: Callable) -> Button:
	var button := _button(caption,callback)
	button.custom_minimum_size.x = _action_height()
	button.flat = true
	button.size_flags_horizontal = SIZE_SHRINK_BEGIN
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	return button

func _open_settings() -> void:
	for child in slot_buttons.get_children():
		slot_buttons.remove_child(child)
		child.queue_free()
	slot_status.text = ""
	for slot in range(DayState.SAVE_SLOTS):
		var entry: Dictionary = DayState.slot_summary(slot)
		var text := "%d번 생애" % (slot + 1)
		if entry.unreadable:
			text += " · 저장을 읽을 수 없음"
		elif slot == DayState.active_slot:
			text += " · %d세 · 플레이 중" % entry.age
		elif entry.age >= 0:
			text += " · %d세 이어하기" % entry.age
		else:
			text += " · 새 생애"
		var button := _button(text,_change_save_slot.bind(slot))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.disabled = entry.unreadable or slot == DayState.active_slot
		slot_buttons.add_child(button)
	var extent := get_viewport_rect().size
	var dialog_size := Vector2i(minf(408,extent.x-36),minf(560,extent.y-84))
	settings_dialog.popup_centered(dialog_size)
	_scroll_to_active_slot.call_deferred()

func _scroll_to_active_slot() -> void:
	if settings_dialog.visible:
		slot_scroll.ensure_control_visible(slot_buttons.get_child(DayState.active_slot))

func _change_save_slot(slot: int) -> void:
	if not DayState.switch_slot(slot):
		slot_status.text = "현재 생애를 저장하거나 선택한 생애를 열 수 없어요."
		return
	settings_dialog.hide()
	_reset_activity_panel()
	spoke_to_jiyun = false
	selected_card = -1
	journal_page = 0
	_render_from_top()

func _confirm_restart_slot() -> void:
	settings_dialog.hide()
	reset_dialog.dialog_text = "%d번 생애를 0세부터 다시 시작합니다. 이전 진행은 같은 칸의 백업에 보관됩니다." % (DayState.active_slot + 1)
	reset_dialog.popup_centered()

func _restart_current_slot() -> void:
	if not DayState.start_over():
		_open_settings()
		slot_status.text = "이전 진행을 보관할 수 없어 재시작하지 않았어요."
		return
	_reset_activity_panel()
	spoke_to_jiyun = false
	selected_card = -1
	_render_from_top()

func _build_ranking() -> void:
	rank_dialog = AcceptDialog.new()
	rank_dialog.title = "생애별 랭킹"
	rank_dialog.transparent_bg = true
	rank_dialog.ok_button_text = "닫기"
	add_child(rank_dialog)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size.x = 360
	panel.add_theme_constant_override("separation",12)
	rank_dialog.add_child(panel)
	rank_filter = OptionButton.new()
	rank_filter.custom_minimum_size.y = _action_height()
	var keys: Array = DayState.RANK_TITLES.keys()
	for index in range(keys.size()):
		rank_filter.add_item(DayState.RANK_TITLES[keys[index]])
	rank_filter.item_selected.connect(func(index: int) -> void:
		_update_ranking(keys[index])
	)
	panel.add_child(rank_filter)
	_rank_status = _label("",15,MUTED)
	panel.add_child(_rank_status)
	_rank_submit = _button("이 생애 점수 등록",_submit_ranking_score)
	_rank_submit.tooltip_text = "익명으로 나이·순자산·인연·아이템 점수를 주간 랭킹에 등록"
	panel.add_child(_rank_submit)
	var rows := ScrollContainer.new()
	rows.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.custom_minimum_size.y = 160
	panel.add_child(rows)
	rank_table = VBoxContainer.new()
	rank_table.size_flags_horizontal = SIZE_EXPAND_FILL
	rank_table.add_theme_constant_override("separation",8)
	rows.add_child(rank_table)

func _open_ranking() -> void:
	rank_dialog.title = DayState.rank_season_code() + " 시즌 랭킹"
	rank_filter.select(0)
	rank_dialog.popup_centered()
	_update_ranking("age")

func _update_ranking(metric: String) -> void:
	_rank_request_id += 1
	var request_id := _rank_request_id
	var online: bool = RankCloud.enabled() and metric in DayState.SEASON_METRICS
	_rank_submit.visible = online
	_rank_submit.disabled = true
	_rank_status.text = ""
	_clear_rank_rows()
	if not online:
		_show_local_ranking(metric)
		return
	_rank_status.text = "온라인 주간 랭킹 불러오는 중"
	var board: Dictionary = await RankCloud.fetch_board(metric)
	if request_id != _rank_request_id or not rank_dialog.visible:
		return
	if board.is_empty():
		_rank_status.text = "온라인 랭킹에 연결하지 못해 비교용 샘플을 표시합니다."
		_show_local_ranking(metric)
		return
	_rank_status.text = "%s 시작 · 등록 %s건" % [str(board.get("season","")),DayState.format_number(int(board.get("count",0)))]
	_rank_submit.disabled = _rank_submitting
	_show_cloud_board(metric,board)

func _submit_ranking_score() -> void:
	if _rank_submitting or not RankCloud.enabled():
		return
	_rank_submitting = true
	_rank_submit.disabled = true
	_rank_status.text = "이 생애의 점수를 등록하는 중"
	var saved: bool = await RankCloud.submit_life()
	_rank_submitting = false
	if not rank_dialog.visible:
		return
	var metric: String = DayState.RANK_TITLES.keys()[rank_filter.selected]
	if saved:
		_update_ranking(metric)
	elif metric in DayState.SEASON_METRICS:
		_rank_status.text = "점수를 등록하지 못했습니다. 다시 시도해 주세요."
		_rank_submit.disabled = false

func _clear_rank_rows() -> void:
	for child in rank_table.get_children():
		rank_table.remove_child(child)
		child.queue_free()

func _show_cloud_board(metric: String, board: Dictionary) -> void:
	var own: Variant = board.get("mine")
	if own is Dictionary:
		var best := _ranking_value(metric,int(own.get("score",0)))
		rank_table.add_child(_label("내 최고 기록 · %s위 · %s" % [
			DayState.format_number(int(own.get("rank",0))),best],17,TINT))
	else:
		rank_table.add_child(_label("점수를 등록하면 내 최고 기록과 순위가 여기 표시됩니다.",16,MUTED))
	for entry: Dictionary in board.get("top",[]):
		var is_mine := bool(entry.get("mine",false))
		_add_rank_row(int(entry.rank),"내 기록" if is_mine else str(entry.name),_ranking_value(metric,int(entry.score)),is_mine)

func _show_local_ranking(metric: String) -> void:
	var benchmarked: bool = metric in DayState.SEASON_METRICS
	var list: Array = DayState.ranking(metric,benchmarked)
	var current := DayState.active_slot+1
	var current_index := list.find_custom(func(entry: Dictionary) -> bool: return entry.slot == current)
	if benchmarked:
		var position: Dictionary = DayState.live_ranks()
		var my_score := _ranking_value(metric,int(list[current_index].score))
		rank_table.add_child(_label("샘플 기준 · %s위 · %s" % [
			DayState.format_number(position[metric]),my_score],17,TINT))
		rank_table.add_child(_label("비교용 샘플 %s개" % DayState.format_number(DayState.RANK_SAMPLE_COUNT),14,MUTED))
	var previous: Variant = null
	var rank := 0
	for index in range(list.size()):
		var entry: Dictionary = list[index]
		if entry.score != previous:
			rank = index+1
			previous = entry.score
		if benchmarked and index >= 5 and absi(index-current_index) > 2:
			continue
		var formatted := _ranking_value(metric,int(entry.score))
		var name_in_row := str(entry.name) if entry.has("sample") else "%d번 생애" % entry.slot
		if entry.slot == current:
			name_in_row = "현재 생애"
		_add_rank_row(rank,name_in_row,formatted,entry.slot == current)

func _add_rank_row(rank: int, life: String, formatted: String, mine: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	var position := _label(DayState.format_number(rank)+"위",16,MUTED)
	position.custom_minimum_size.x = 64
	position.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(position)
	var life_name := _label(life,16,TINT if mine else INK)
	life_name.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(life_name)
	var score := _label(formatted,16)
	score.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(score)
	rank_table.add_child(row)
	rank_table.add_child(HSeparator.new())

func _ranking_value(metric: String, score: int) -> String:
	match metric:
		"wealth": return _won(score)
		"public": return DayState.PUBLIC_ROLES[score]
		"business": return DayState.BUSINESS_LEVELS[score]
	var unit := "세" if metric == "age" else ("점" if metric in ["friend","items"] else "회")
	return "%s%s" % [DayState.format_number(score),unit]

func _build_settings() -> void:
	settings_dialog = Window.new()
	settings_dialog.title = "환경 설정"
	settings_dialog.transparent_bg = true
	settings_dialog.transient = true
	settings_dialog.exclusive = true
	settings_dialog.unresizable = true
	settings_dialog.wrap_controls = false
	settings_dialog.visible = false
	settings_dialog.close_requested.connect(settings_dialog.hide)
	add_child(settings_dialog)
	reset_dialog = ConfirmationDialog.new()
	reset_dialog.title = "처음부터 재시작"
	reset_dialog.ok_button_text = "재시작"
	reset_dialog.cancel_button_text = "취소"
	reset_dialog.confirmed.connect(_restart_current_slot)
	add_child(reset_dialog)

	var preferences := ConfigFile.new()
	var testing := OS.has_environment("TAROT_TEST") or DayState.judge_demo
	if not testing:
		preferences.load(SETTINGS_PATH)
	var card := Panel.new()
	card.add_theme_stylebox_override("panel",_box(PAPER,LINE,16))
	card.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	settings_dialog.add_child(card)
	var page_scroll := ScrollContainer.new()
	page_scroll.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	page_scroll.offset_top = 16
	page_scroll.offset_left = 16
	page_scroll.offset_right = -16
	page_scroll.offset_bottom = -16
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(page_scroll)
	var fields := VBoxContainer.new()
	fields.size_flags_horizontal = SIZE_EXPAND_FILL
	fields.add_theme_constant_override("separation",12)
	page_scroll.add_child(fields)
	fields.add_child(_label("게임 버전 · %s" % ProjectSettings.get_setting("application/config/version"),16,MUTED))
	var audio := CheckButton.new()
	audio.text = "배경 음악"
	audio.custom_minimum_size.y = _action_height()
	audio.button_pressed = bool(preferences.get_value("audio","music",false))
	fields.add_child(audio)
	fields.add_child(HSeparator.new())
	fields.add_child(_label("생애 저장 · %d칸" % DayState.SAVE_SLOTS,20))
	slot_scroll = ScrollContainer.new()
	slot_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	slot_scroll.follow_focus = true
	slot_scroll.custom_minimum_size.y = clampf(get_viewport_rect().size.y * 0.30,160,256)
	fields.add_child(slot_scroll)
	slot_buttons = VBoxContainer.new()
	slot_buttons.size_flags_horizontal = SIZE_EXPAND_FILL
	slot_buttons.add_theme_constant_override("separation",4)
	slot_scroll.add_child(slot_buttons)
	slot_status = _label("",14,MUTED)
	fields.add_child(slot_status)
	if GameService.portrait_sheet != null:
		fields.add_child(_button("내 초상 미리 보기",func() -> void:
			settings_dialog.hide()
			_select_location("avatar")
		))
	fields.add_child(_button("초기화 · 처음부터 재시작",_confirm_restart_slot))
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
	var previous_stress: int = DayState.stress
	if DayState.train():
		var result := "체력 +1"
		if DayState.stress != previous_stress:
			result += " · 스트레스 %d → %d" % [previous_stress,DayState.stress]
		if DayState.capacity < DayState.MAX_ENERGY and DayState.training_progress >= DayState.TRAINING_FOR_CAPACITY:
			result += " · 다음 해 행동력 한도 +1"
		_feedback("운동하기",1,result)

func _choose_career(recipient: String) -> void:
	if DayState.choose_career(recipient):
		_render_from_top()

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
	var was_birth: bool = DayState.age == 0
	if was_birth and GameService.portrait_busy:
		return
	var advanced: bool = DayState.advance_from_birth() if was_birth and DayState.birth_oracle else DayState.advance_year()
	if advanced:
		if was_birth:
			GameService.complete_portrait_setup()
		_reset_activity_panel()
		spoke_to_jiyun = false
		selected_card = -1
		_render_from_top()

func _reveal() -> void:
	if DayState.reveal():
		_render()

func _restart() -> void:
	spoke_to_jiyun = false
	selected_card = -1
	_start_from_birth()

func _open_jiyun() -> void:
	var speaker: String = LifeDialogue.JIYUN.name
	var context: String = DayState.route + ":" + str(DayState.workshop_ready)
	var repeated: bool = DayState.has_conversation(speaker,context)
	var lines := LifeDialogue.jiyun_lines(DayState.age,DayState.route,DayState.workshop_ready,repeated)
	DayState.log_conversation(speaker,context,lines)
	overlay.show()
	dialogue.open_dialogue(speaker,lines,JIYUN)
	dialogue.get_node("Panel/Next").grab_focus()

func _build_dialogue() -> void:
	overlay = ColorRect.new()
	overlay.color = Color(0.07,0.06,0.05,0.68)
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	overlay.hide()
	add_child(overlay)
	dialogue = PBDialogueBox.new()
	dialogue.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	dialogue.offset_top = -236
	dialogue.offset_left = 24
	dialogue.offset_right = -24
	dialogue.offset_bottom = -24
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
	body.language = "ko"
	body.add_theme_constant_override("line_separation",6)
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
