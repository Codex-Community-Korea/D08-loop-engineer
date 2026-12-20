extends Node2D

const DAY_SCENE := "res://scenes/tarot_day.tscn"
const LifeTheme := preload("res://scripts/life_theme.gd")
const MAP_SIZE := Vector2(336,432)
const STOPS := {
	"school":"학교","gym":"운동장","room":"아파트","gear":"보관실",
	"journal":"도서관","bank":"은행","tarot":"타로집",
}
const SITE_BOUNDS := {
	1990: {
		"school":Rect2(14,40,123,91), "journal":Rect2(200,43,124,89),
		"room":Rect2(16,191,120,129), "gym":Rect2(167,152,158,94),
		"gear":Rect2(183,255,137,66), "tarot":Rect2(25,330,98,75), "bank":Rect2(204,335,103,70),
	},
	2000: {
		"school":Rect2(19,34,124,95), "journal":Rect2(199,41,123,90),
		"room":Rect2(12,192,130,130), "gym":Rect2(173,158,155,99),
		"gear":Rect2(184,257,143,67), "tarot":Rect2(24,334,106,74), "bank":Rect2(194,333,114,74),
	},
	2010: {
		"school":Rect2(17,34,123,92), "journal":Rect2(201,35,122,92),
		"room":Rect2(12,197,125,137), "gym":Rect2(176,173,156,85),
		"gear":Rect2(193,269,132,69), "tarot":Rect2(33,350,85,61), "bank":Rect2(193,351,116,65),
	},
	2020: {
		"school":Rect2(19,32,123,93), "journal":Rect2(197,33,126,94),
		"room":Rect2(15,185,123,139), "gym":Rect2(186,167,142,89),
		"gear":Rect2(193,268,128,60), "tarot":Rect2(31,347,84,66), "bank":Rect2(195,347,116,68),
	},
	2030: {
		"school":Rect2(17,36,119,90), "journal":Rect2(198,40,126,90),
		"room":Rect2(12,196,125,145), "gym":Rect2(182,171,143,84),
		"gear":Rect2(191,279,134,65), "tarot":Rect2(25,353,96,64), "bank":Rect2(198,352,116,68),
	},
	2040: {
		"school":Rect2(18,36,128,92), "journal":Rect2(199,34,124,97),
		"room":Rect2(14,202,125,134), "gym":Rect2(176,175,155,89),
		"gear":Rect2(194,278,129,66), "tarot":Rect2(28,350,99,60), "bank":Rect2(204,348,106,66),
	},
	2050: {
		"school":Rect2(19,21,125,109), "journal":Rect2(199,36,125,96),
		"room":Rect2(13,199,126,130), "gym":Rect2(190,175,142,83),
		"gear":Rect2(187,267,135,69), "tarot":Rect2(32,345,96,65), "bank":Rect2(196,342,113,73),
	},
	2060: {
		"school":Rect2(17,43,126,86), "journal":Rect2(193,39,131,95),
		"room":Rect2(15,199,117,137), "gym":Rect2(174,171,153,86),
		"gear":Rect2(184,273,137,64), "tarot":Rect2(30,352,95,61), "bank":Rect2(194,350,111,64),
	},
	2070: {
		"school":Rect2(17,39,124,92), "journal":Rect2(197,37,128,96),
		"room":Rect2(13,205,123,134), "gym":Rect2(190,163,139,92),
		"gear":Rect2(185,272,135,66), "tarot":Rect2(31,342,100,70), "bank":Rect2(195,341,116,72),
	},
}
const PAPER := LifeTheme.BACKGROUND
const INK := LifeTheme.INK
const GOLD := LifeTheme.GOLD

var _level: Node2D
var decade: int
var _markers: Dictionary = {}
var _settings: Button
var _ranking: Button
var _stamp: Label
var _era_caption: Label
var _life_status: PanelContainer
var _rank_summary: Label
var _actions: GridContainer
var _close_year: Button
var _dock: PanelContainer

func _ready() -> void:
	var back_layer := CanvasLayer.new()
	back_layer.layer = -1
	add_child(back_layer)
	var matte := ColorRect.new()
	matte.color = PAPER
	matte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back_layer.add_child(matte)
	matte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_map()
	_build_hud()
	get_viewport().size_changed.connect(_arrange)
	_life_status.minimum_size_changed.connect(_arrange)
	_arrange()

func _build_map() -> void:
	decade = (DayState.BIRTH_YEAR+DayState.age) / 10 * 10
	_level = Node2D.new()
	_level.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_level)
	var terrain := Sprite2D.new()
	terrain.texture = load("res://assets/neighborhood/maps/%d.png" % decade)
	terrain.centered = false
	terrain.scale = MAP_SIZE/terrain.texture.get_size()
	_level.add_child(terrain)

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	_life_status = LifeTheme.life_status()
	hud.add_child(_life_status)
	_stamp = _label("동네 지도",32)
	_stamp.add_theme_font_override("font",LifeTheme.HEADING)
	hud.add_child(_stamp)
	_settings = _button("설정")
	LifeTheme.navigation_pill(_settings)
	_settings.pressed.connect(func() -> void:
		DayState.open_settings_on_arrival = true
		get_tree().change_scene_to_file(DAY_SCENE)
	)
	hud.add_child(_settings)
	_ranking = _button("랭킹")
	LifeTheme.navigation_pill(_ranking)
	_ranking.pressed.connect(func() -> void:
		DayState.open_rank_on_arrival = true
		get_tree().change_scene_to_file(DAY_SCENE)
	)
	hud.add_child(_ranking)
	_era_caption = _label("%d년 · %s" % [DayState.BIRTH_YEAR+DayState.age,DayState.home_name()],16)
	_era_caption.add_theme_color_override("font_color",LifeTheme.MUTED)
	hud.add_child(_era_caption)
	_rank_summary = _label(DayState.live_rank_summary(),15)
	_rank_summary.add_theme_color_override("font_color",LifeTheme.MUTED)
	hud.add_child(_rank_summary)
	for location in STOPS:
		var marker := Button.new()
		var name_in_map: String = DayState.home_name() if location == "room" else STOPS[location]
		marker.tooltip_text = name_in_map
		marker.accessibility_name = name_in_map
		marker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		marker.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		marker.add_theme_stylebox_override("hover",_style(Color(0.27,0.19,0.12,0.18),GOLD,6))
		marker.add_theme_stylebox_override("pressed",_style(Color(0.27,0.19,0.12,0.25),GOLD,6))
		marker.pressed.connect(_enter_location.bind(location))
		hud.add_child(marker)
		var tag := PanelContainer.new()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tag_style := LifeTheme.box(Color("#1b1917e8"),Color.TRANSPARENT,4,0)
		tag_style.set_content_margin_all(4)
		tag_style.content_margin_left = 8
		tag_style.content_margin_right = 8
		tag.add_theme_stylebox_override("panel",tag_style)
		marker.add_child(tag)
		tag.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		tag.grow_horizontal = Control.GROW_DIRECTION_BOTH
		tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
		var available: bool = location == "tarot" and DayState.is_oracle_age() and not DayState.resolved and not DayState.life_ended
		var label := _label(name_in_map + (" · 열림" if available else ""),16)
		if available:
			label.add_theme_color_override("font_color",GOLD)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.add_child(label)
		_markers[location] = marker
	_actions = LifeTheme.year_actions(_enter_location,LifeTheme.touch_height(get_window().size))
	hud.add_child(_actions)
	_close_year = _button("올해 정리  ›")
	LifeTheme.accent(_close_year)
	_close_year.pressed.connect(_enter_location.bind("room","review"))
	hud.add_child(_close_year)
	var playable: bool = DayState.age >= 5 and not DayState.life_ended
	_close_year.visible = playable
	_actions.visible = playable
	var year_place: String = DayState.year_location()
	_dock = LifeTheme.navigation([
		["map","동네 지도",func() -> void: pass,true],
		["life","생애",_enter_location.bind(year_place),false],
		["network","인연",_enter_location.bind("relationships"),false],
		["journal","일기장",_enter_location.bind("journal"),false],
		["items","아이템",_enter_location.bind("gear"),false],
	],LifeTheme.touch_height(get_window().size))
	hud.add_child(_dock)

func _label(caption: String, size: int) -> Label:
	var label := Label.new()
	label.text = caption
	label.language = "ko"
	label.add_theme_font_override("font",LifeTheme.BODY)
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",INK)
	return label

func _style(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(4)
	return box

func _button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(56,48)
	button.add_theme_font_override("font",LifeTheme.BODY)
	button.add_theme_font_size_override("font_size",16)
	for state in ["font_color","font_hover_color","font_pressed_color"]:
		button.add_theme_color_override(state,INK)
	button.add_theme_stylebox_override("normal",LifeTheme.box(LifeTheme.SURFACE,LifeTheme.LINE,12))
	button.add_theme_stylebox_override("hover",LifeTheme.box(LifeTheme.ACTIVE,LifeTheme.LINE,12))
	button.add_theme_stylebox_override("pressed",LifeTheme.box(LifeTheme.ACTIVE,GOLD,12))
	button.add_theme_stylebox_override("focus",LifeTheme.box(Color.TRANSPARENT,GOLD,12,2))
	return button

func _arrange() -> void:
	var bounds := get_viewport_rect().size
	var touch := LifeTheme.touch_height(get_window().size)
	var status_height := _life_status.get_combined_minimum_size().y
	var map_top := 120.0+status_height
	for item: Control in _actions.get_children():
		item.custom_minimum_size.y = maxf(touch,68)
	var action_height := maxf(100,_actions.get_combined_minimum_size().y)
	var dock_height := _dock.get_combined_minimum_size().y
	var footer_height: float = (action_height + touch + 32.0 if _close_year.visible else 24.0)+dock_height+8.0
	var scale_factor := minf((bounds.x-48)/MAP_SIZE.x,(bounds.y-map_top-footer_height)/MAP_SIZE.y)
	_level.scale = Vector2.ONE*scale_factor
	_level.position = Vector2((bounds.x-MAP_SIZE.x*scale_factor)*0.5,map_top)
	_life_status.position = Vector2(24,24)
	_life_status.size = Vector2(bounds.x-48,status_height)
	_stamp.position = Vector2(24,48+status_height)
	_settings.size.y = touch
	_ranking.size.y = touch
	_settings.position = Vector2(bounds.x-_settings.size.x-24,40+status_height)
	_ranking.position = _settings.position-Vector2(_ranking.size.x+8,0)
	_era_caption.position = Vector2(24,26+status_height)
	_rank_summary.position = Vector2(24,93+status_height)
	for location in _markers:
		var marker: Button = _markers[location]
		var region := _marker_rect(location,scale_factor,touch)
		marker.position = region.position
		marker.size = region.size
	var below := _level.position.y+MAP_SIZE.y*scale_factor
	_actions.position = Vector2(24,below+12)
	_actions.size = Vector2(bounds.x-48,action_height)
	_close_year.position = Vector2(24,below+action_height+20)
	_close_year.size = Vector2(bounds.x-48,touch)
	_dock.position = Vector2(24,bounds.y-dock_height-12)
	_dock.size = Vector2(bounds.x-48,dock_height)

func _marker_rect(location: String, scale_factor: float, touch: float) -> Rect2:
	var landmark: Rect2 = _site_bounds(location)
	var center := _level.to_global(landmark.get_center())
	var target := (landmark.size*scale_factor).max(Vector2.ONE*touch)
	var boundary := Rect2(center-target/2.0,target)
	var top := boundary.position.y
	var bottom := boundary.end.y
	for other_id in STOPS:
		if location == other_id:
			continue
		var other_center := _site_bounds(other_id).get_center()
		if absf(other_center.x-landmark.get_center().x) > MAP_SIZE.x/3.0:
			continue
		var other_y := _level.to_global(other_center).y
		var partition := (center.y+other_y)*0.5
		if other_y < center.y:
			top = maxf(top,partition+1.0)
		else:
			bottom = minf(bottom,partition-1.0)
	return Rect2(boundary.position.x,top,boundary.size.x,bottom-top)

func _site_bounds(location: String) -> Rect2:
	return SITE_BOUNDS[decade][location]

func _enter_location(location: String, panel := "") -> void:
	DayState.select_location(location)
	DayState.neighborhood_panel = panel
	get_tree().change_scene_to_file(DAY_SCENE)
