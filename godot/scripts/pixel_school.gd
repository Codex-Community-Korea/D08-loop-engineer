extends Node2D

const CITY := preload("res://assets/kenney-city.png")
const VILLAGE := preload("res://assets/kenney-village.png")
const TILE := 32
const ORIGIN := Vector2(14,112)
const HUB := "res://scenes/tarot_day.tscn"

@export var indoors := false
var player: PBTopDownPlayer
var friend_point: PixelTalkPoint
var _hint: Label

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_install_keys()
	_add_boundaries()
	_add_portal()
	_add_player()
	if indoors:
		_add_classroom()
	else:
		var school := _map_label("학교",Vector2(242,126),17)
		school.size = Vector2(88,24)
		school.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_hud()

func _draw() -> void:
	for y in range(14):
		for x in range(16):
			var cell := Vector2i(x,y)
			if indoors:
				var floor_tile := Vector2i(1,25) if (x+y)%3==0 else Vector2i(0,25)
				_draw_tile(VILLAGE,floor_tile,cell)
				if y==0 or x==0 or x==15:
					_draw_tile(VILLAGE,Vector2i(26,17),cell)
			else:
				_draw_tile(VILLAGE,Vector2i(5,0),cell)
				if x in [7,8,9] and y >= 5:
					_draw_tile(CITY,Vector2i(1,3),cell)
				if y == 10:
					_draw_tile(CITY,Vector2i(1,3),cell)
	if indoors:
		for cell: Vector2i in [Vector2i(4,5),Vector2i(7,5),Vector2i(10,5),Vector2i(4,8),Vector2i(7,8),Vector2i(10,8)]:
			_draw_tile(VILLAGE,Vector2i(19,3),cell)
			_draw_tile(VILLAGE,Vector2i(20,3),cell+Vector2i(1,0))
	else:
		for y in range(4):
			for x in range(7):
				_draw_tile(CITY,Vector2i(17+x, y),Vector2i(5+x,1+y))
		_draw_tile(CITY,Vector2i(14,13),Vector2i(8,4))
		for cell: Vector2i in [Vector2i(1,2),Vector2i(2,5),Vector2i(13,2),Vector2i(14,5),Vector2i(1,12),Vector2i(14,12)]:
			_draw_tile(VILLAGE,Vector2i(14,10),cell)

func _draw_tile(asset: Texture2D, source: Vector2i, destination: Vector2i) -> void:
	var xy := ORIGIN + Vector2(destination)*TILE
	draw_texture_rect_region(asset,Rect2(xy,Vector2(TILE,TILE)),Rect2(Vector2(source)*17,Vector2(16,16)))

func _center(cell: Vector2i) -> Vector2:
	return ORIGIN + Vector2(cell)*TILE + Vector2(16,16)

func _collider(offset: Vector2, size: Vector2) -> void:
	var obstacle := StaticBody2D.new()
	obstacle.position = offset
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	obstacle.add_child(collider)
	add_child(obstacle)

func _add_boundaries() -> void:
	var span := Vector2(16*TILE,14*TILE)
	var mid := ORIGIN + span/2
	_collider(Vector2(mid.x,ORIGIN.y-4),Vector2(span.x,8))
	_collider(Vector2(mid.x,ORIGIN.y+span.y+4),Vector2(span.x,8))
	_collider(Vector2(ORIGIN.x-4,mid.y),Vector2(8,span.y))
	_collider(Vector2(ORIGIN.x+span.x+4,mid.y),Vector2(8,span.y))
	if not indoors:
		_collider(_center(Vector2i(8,2))+Vector2(0,16),Vector2(7*TILE,4*TILE))

func _add_portal() -> void:
	var portal := PBZonePortal.new()
	portal.position = _center(Vector2i(8,12) if indoors else Vector2i(8,5))
	portal.target_scene = "res://scenes/pixel_yard.tscn" if indoors else "res://scenes/pixel_classroom.tscn"
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(38,24)
	collision.shape = shape
	portal.add_child(collision)
	add_child(portal)
	var marker := Polygon2D.new()
	marker.polygon = PackedVector2Array([Vector2(-21,-12),Vector2(21,-12),Vector2(21,12),Vector2(-21,12)])
	marker.color = Color("#edc48d95")
	portal.add_child(marker)
	var signs := _map_label("교정으로" if indoors else "교실 입구", portal.position+Vector2(-42,14),14)
	signs.size = Vector2(85,24)
	signs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _add_player() -> void:
	player = PBTopDownPlayer.new()
	player.name = "Player"
	player.position = _center(Vector2i(8,10) if indoors else Vector2i(8,11))
	player.move_speed = 150
	player.interact_distance = 48
	var box := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(19,15)
	box.shape = shape
	player.add_child(box)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = SpriteFrames.new()
	sprite.scale = Vector2(2,2)
	sprite.position = Vector2(0,-7)
	var directions := ["down","left","right","up"]
	for index in range(4):
		var facing_name: String = directions[index]
		var idle := "idle_" + facing_name
		var walk := "walk_" + facing_name
		sprite.sprite_frames.add_animation(idle)
		sprite.sprite_frames.add_frame(idle,_character(index,0))
		sprite.sprite_frames.add_animation(walk)
		sprite.sprite_frames.set_animation_speed(walk,9)
		for frame in [1,0,2,0]:
			sprite.sprite_frames.add_frame(walk,_character(index,frame))
	player.add_child(sprite)
	add_child(player)
	sprite.play("idle_down")

func _character(direction: int, frame: int) -> AtlasTexture:
	var tile := AtlasTexture.new()
	tile.atlas = CITY
	tile.region = Rect2(Vector2(23+direction,frame)*17,Vector2(16,16))
	return tile

func _add_classroom() -> void:
	for cell: Vector2i in [Vector2i(4,5),Vector2i(7,5),Vector2i(10,5),Vector2i(4,8),Vector2i(7,8),Vector2i(10,8)]:
		_collider(_center(cell)+Vector2(16,0),Vector2(58,24))
	friend_point = PixelTalkPoint.new()
	friend_point.position = _center(Vector2i(10,3))
	friend_point.chosen.connect(_talk_to_jiyun)
	var sprite := Sprite2D.new()
	sprite.texture = _character(0,4)
	sprite.scale = Vector2(2,2)
	friend_point.add_child(sprite)
	add_child(friend_point)
	_map_label("지윤",friend_point.position+Vector2(-16,-46),16)

func _map_label(caption: String, at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = at
	label.text = caption
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Malgun Gothic","Noto Sans CJK KR","Arial"])
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color("#fff8eb"))
	label.add_theme_color_override("font_shadow_color",Color("#252d23"))
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",2)
	add_child(label)
	return label

func _add_hud() -> void:
	_map_label("방과 후 교실" if indoors else "학교 앞 골목",Vector2(18,23),26)
	_map_label("지윤에게 가까이 가서 대화하세요." if indoors else "학교 입구까지 걸어가 교실에 들어가세요.",Vector2(18,65),16)
	_hint = _map_label("방향키 / WASD · 대화 E 또는 Enter",Vector2(18,583),16)
	for data in [["←","ui_left",18,633],["↑","ui_up",73,633],["↓","ui_down",128,633],["→","ui_right",183,633]]:
		var button := _control(str(data[0]),Vector2(data[2],data[3]),Vector2(50,48))
		var action := str(data[1])
		button.button_down.connect(func() -> void: Input.action_press(action))
		button.button_up.connect(func() -> void: Input.action_release(action))
	var interact := _control("대화",Vector2(330,633),Vector2(90,48))
	interact.disabled = not indoors
	interact.pressed.connect(_talk_button)
	_control("일상 화면으로",Vector2(330,707),Vector2(176,48)).pressed.connect(_back_to_hub)

func _control(caption: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	button.focus_mode = Control.FOCUS_NONE
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Malgun Gothic","Noto Sans CJK KR","Arial"])
	button.add_theme_font_override("font",font)
	add_child(button)
	return button

func _talk_button() -> void:
	if friend_point and player.position.distance_to(friend_point.position) <= player.interact_distance:
		_talk_to_jiyun()
	elif indoors:
		_hint.text = "지윤에게 조금 더 가까이 가세요."

func _talk_to_jiyun() -> void:
	DayState.select_location("school")
	DayState.open_friend_on_arrival = DayState.choice == ""
	_back_to_hub()

func _back_to_hub() -> void:
	for action in ["ui_left","ui_right","ui_up","ui_down"]:
		if Input.is_action_pressed(action):
			Input.action_release(action)
	get_tree().change_scene_to_file(HUB)

func _install_keys() -> void:
	var keys := {"ui_left":KEY_A,"ui_right":KEY_D,"ui_up":KEY_W,"ui_down":KEY_S,"ui_accept":KEY_E}
	for action: String in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keys[action]
		if not InputMap.action_has_event(action,event):
			InputMap.action_add_event(action,event)
