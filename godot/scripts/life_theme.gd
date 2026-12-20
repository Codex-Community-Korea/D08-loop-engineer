extends RefCounted

const BODY := preload("res://assets/fonts/MaruBuri-Regular.ttf")
const HEADING := preload("res://assets/fonts/MaruBuri-SemiBold.ttf")
const ActionGlyph := preload("res://scripts/action_glyph.gd")
const BACKGROUND := Color("#171614")
const SURFACE := Color("#24221f")
const ACTIVE := Color("#302c27")
const INK := Color("#f6edde")
const MUTED := Color("#c2b6a3")
const GOLD := Color("#e4c28e")
const PAPER_INK := Color("#f0e3cc")
const LINE := Color("#453d34")
const DARK_INK := Color("#241c12")

static func box(fill: Color, edge: Color, radius: int, border := 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border)
	style.set_content_margin_all(8)
	return style

static func touch_height(window_size: Vector2i, minimum := 48.0) -> float:
	var scale_factor := maxf(0.1,minf(window_size.x/540.0,window_size.y/880.0))
	return maxf(minimum,ceilf(44.0/scale_factor))

static func accent(button: Button) -> void:
	button.add_theme_stylebox_override("normal",box(PAPER_INK,PAPER_INK,10,0))
	button.add_theme_stylebox_override("hover",box(PAPER_INK.lightened(0.12),PAPER_INK,10,0))
	button.add_theme_stylebox_override("pressed",box(PAPER_INK.darkened(0.12),PAPER_INK,10,0))
	button.add_theme_color_override("font_color",DARK_INK)
	button.add_theme_color_override("font_hover_color",DARK_INK)
	button.add_theme_color_override("font_pressed_color",DARK_INK)
	button.add_theme_color_override("font_focus_color",DARK_INK)
	button.add_theme_font_override("font",HEADING)

static func navigation_pill(button: Button) -> void:
	button.flat = false
	var base := box(SURFACE,Color.TRANSPARENT,10,0)
	base.content_margin_left = 14
	base.content_margin_right = 14
	var hover := base.duplicate() as StyleBoxFlat
	hover.bg_color = ACTIVE
	button.add_theme_stylebox_override("normal",base)
	button.add_theme_stylebox_override("hover",hover)
	button.add_theme_stylebox_override("pressed",hover)
	button.add_theme_stylebox_override("focus",box(Color.TRANSPARENT,GOLD,10,2))

static func life_status() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "LifeStatus"
	panel.add_theme_stylebox_override("panel",box(SURFACE,LINE,12))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	panel.add_child(stack)
	var summary := HBoxContainer.new()
	summary.name = "Summary"
	stack.add_child(summary)
	var assets: int = DayState.net_assets()
	for item in [
		["나이","%d세" % DayState.age,""],
		["순자산",_compact_assets(assets),DayState.format_won(assets)],
		["행동력","%d/%d" % [DayState.energy,DayState.capacity],"올해 남은 행동력"],
		["스트레스","%d/%d" % [DayState.stress,DayState.MAX_STRESS],
			"연말 스트레스가 %d 이상이면 다음 해 시작 행동력 −1" % DayState.STRESS_ENERGY_THRESHOLD],
	]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",0)
		column.add_child(_tile_label(item[0],BODY,16,MUTED))
		var emphasized: bool = item[0] == "행동력" or (item[0] == "스트레스" and DayState.stress >= DayState.STRESS_ENERGY_THRESHOLD)
		column.add_child(_tile_label(item[1],HEADING,22,GOLD if emphasized else INK))
		column.tooltip_text = item[2]
		summary.add_child(column)

	var divider := HSeparator.new()
	var divider_line := StyleBoxLine.new()
	divider_line.color = LINE
	divider.add_theme_stylebox_override("separator",divider_line)
	stack.add_child(divider)
	var stats := HBoxContainer.new()
	stats.name = "Stats"
	stats.add_theme_constant_override("separation",12)
	stack.add_child(stats)

	var intelligence: int = DayState.intelligence()
	var trained_to_limit: bool = DayState.capacity >= DayState.MAX_ENERGY
	var training_target: int = DayState.TRAINING_FOR_CAPACITY
	for stat in [
		["지능",str(intelligence),intelligence,DayState.INVESTMENT_STUDY_CAP,"모의 투자 확률 보정 · 지능 %d에서 최대" % DayState.INVESTMENT_STUDY_CAP],
		["체력",str(DayState.training_total),training_target if trained_to_limit else DayState.training_progress,training_target,
			"행동력 한도 최대" if trained_to_limit else "행동력 한도 증가 · 운동 %d/%d" % [DayState.training_progress,training_target]],
		["인연",str(DayState.network_points),DayState.network_points,DayState.REEMPLOYMENT_NETWORK_GOAL,
			"재취업에 필요한 인연 점수 · %d" % DayState.REEMPLOYMENT_NETWORK_GOAL],
		["자기관리",str(DayState.presentation),DayState.presentation,DayState.NETWORK_STYLE_BONUS_CAP,
			"모임의 인연 점수 보너스 · 자기관리 %d에서 최대" % DayState.NETWORK_STYLE_BONUS_CAP],
	]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",4)
		column.tooltip_text = stat[4]
		var caption := HBoxContainer.new()
		caption.add_theme_constant_override("separation",4)
		var label := _tile_label(stat[0],BODY,15,MUTED)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		caption.add_child(label)
		caption.add_child(_tile_label(stat[1],HEADING,16,INK))
		column.add_child(caption)

		var meter := ProgressBar.new()
		meter.custom_minimum_size.y = 4
		meter.show_percentage = false
		meter.max_value = stat[3]
		meter.value = stat[2]
		meter.tooltip_text = stat[4]
		meter.accessibility_name = "%s %s · %s" % [stat[0],stat[1],stat[4]]
		var track := box(LINE,Color.TRANSPARENT,2,0)
		track.set_content_margin_all(0)
		var fill := box(GOLD,Color.TRANSPARENT,2,0)
		fill.set_content_margin_all(0)
		meter.add_theme_stylebox_override("background",track)
		meter.add_theme_stylebox_override("fill",fill)
		column.add_child(meter)
		stats.add_child(column)
	return panel

static func _compact_assets(amount: int) -> String:
	if absi(amount) >= 100000000:
		return ("%0.1f" % (amount/100000000.0)).trim_suffix(".0") + "억"
	if absi(amount) >= 10000:
		return ("%0.1f" % (amount/10000.0)).trim_suffix(".0") + "만"
	return DayState.format_won(amount)

static func tile(symbol: String, title: String, detail := "") -> Button:
	var button := Button.new()
	button.text = title if detail == "" else "%s\n%s" % [title,detail]
	button.accessibility_name = title if detail == "" else "%s · %s" % [title,detail]
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0,64)
	button.set_meta("touch_height",64)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
		button.add_theme_color_override(state,Color.TRANSPARENT)
	button.add_theme_stylebox_override("normal",box(SURFACE,LINE,12,0))
	button.add_theme_stylebox_override("hover",box(ACTIVE,LINE,10))
	button.add_theme_stylebox_override("pressed",box(ACTIVE,LINE,10))
	button.add_theme_stylebox_override("disabled",box(BACKGROUND,LINE,10,0))
	button.add_theme_stylebox_override("focus",box(Color.TRANSPARENT,GOLD,10,2))
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation",0)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glyph := ActionGlyph.new()
	glyph.symbol = symbol
	glyph.custom_minimum_size.y = 20
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(glyph)
	stack.add_child(_tile_label(title,HEADING,17,INK))
	if detail != "":
		stack.add_child(_tile_label(detail,BODY,14,MUTED))
	button.add_child(stack)
	return button

static func _tile_label(value: String, font: Font, size: int, color: Color) -> Label:
	var caption := Label.new()
	caption.text = value
	caption.language = "ko"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font",font)
	caption.add_theme_font_size_override("font_size",size)
	caption.add_theme_color_override("font_color",color)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return caption

static func year_actions(on_select: Callable, touch: float) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	for plan in [["study","공부","school",5,1],["train","운동","gym",5,1],
			["work","일","school",15,2],["network","모임","journal",15,1],
			["friend","만남","school",5,1],["leisure","여가","room",5,1],
			["rest","휴식","room",5,0],["goal","올해 목표","room",5,0]]:
		var id: String = plan[0]
		var status := _year_action_status(id,plan[3],plan[4])
		var action := tile(id,plan[1],status)
		action.name = id
		action.disabled = DayState.age < plan[3] or status in ["올해 마감","올해 완료","행동력 부족","스트레스 없음"]
		if action.disabled:
			action.modulate = Color(1.0,1.0,1.0,0.64)
		action.size_flags_vertical = Control.SIZE_EXPAND_FILL
		action.custom_minimum_size.y = maxf(touch,68)
		action.pressed.connect(on_select.bind(plan[2],id))
		grid.add_child(action)
	return grid

static func navigation(entries: Array, touch: float) -> PanelContainer:
	var dock := PanelContainer.new()
	var dock_style := box(SURFACE,LINE,12)
	dock_style.set_content_margin_all(4)
	dock.add_theme_stylebox_override("panel",dock_style)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",4)
	dock.add_child(tabs)
	for entry in entries:
		var button := tile(entry[0],entry[1])
		button.pressed.connect(entry[2])
		button.set_meta("touch_height",56)
		button.custom_minimum_size.y = maxf(56,touch)
		button.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		if entry[3]:
			button.add_theme_stylebox_override("normal",box(ACTIVE,LINE,8))
		tabs.add_child(button)
	return dock

static func _year_action_status(id: String, age_required: int, cost: int) -> String:
	if DayState.age < age_required:
		return "%d세부터" % age_required
	if id == "goal":
		if DayState.year_goal != "":
			return "달성" if DayState.year_goal_met() else "진행 중"
		return "정하기" if DayState.can_choose_year_goal() else "다음 해"
	if DayState.resolved:
		return "올해 마감"
	if id in DayState.annual_done or (id == "train" and DayState.workouts_year >= DayState.MAX_WORKOUTS_PER_YEAR):
		return "올해 완료"
	if id == "leisure":
		return "생활 활동"
	if id == "rest":
		return "스트레스 완화" if DayState.stress > 0 else "스트레스 없음"
	if not DayState.can_spend_activity_energy(age_required,cost):
		return "행동력 부족"
	return "행동력 %d" % cost

static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = BODY
	theme.default_font_size = 17
	theme.set_color("font_color","Label",INK)
	theme.set_color("default_color","RichTextLabel",INK)
	for type in ["Button","OptionButton","CheckButton"]:
		theme.set_color("font_color",type,INK)
		theme.set_color("font_hover_color",type,INK)
		theme.set_color("font_pressed_color",type,INK)
		theme.set_color("font_focus_color",type,INK)
		theme.set_color("font_disabled_color",type,MUTED)
		theme.set_stylebox("normal",type,box(SURFACE,LINE,10))
		theme.set_stylebox("hover",type,box(ACTIVE,LINE,10))
		theme.set_stylebox("pressed",type,box(ACTIVE,LINE,10))
		theme.set_stylebox("disabled",type,box(BACKGROUND,LINE,10))
		theme.set_stylebox("focus",type,box(Color.TRANSPARENT,GOLD,10,2))
	var divider := StyleBoxLine.new()
	divider.color = LINE
	theme.set_stylebox("separator","HSeparator",divider)
	var dialog_surface := box(SURFACE,LINE,16)
	dialog_surface.set_content_margin_all(16)
	theme.set_stylebox("panel","AcceptDialog",dialog_surface)
	theme.set_stylebox("panel","ConfirmationDialog",dialog_surface)
	var window_border := box(SURFACE,LINE,16)
	window_border.expand_margin_top = 36
	theme.set_stylebox("embedded_border","Window",window_border)
	theme.set_stylebox("embedded_unfocused_border","Window",window_border)
	theme.set_color("title_color","Window",INK)
	theme.set_color("title_outline_modulate","Window",Color.TRANSPARENT)
	theme.set_font("title_font","Window",HEADING)
	theme.set_font_size("title_font_size","Window",18)
	theme.set_constant("title_height","Window",34)
	return theme
