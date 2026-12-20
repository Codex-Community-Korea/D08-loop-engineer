extends TextureRect

const Catalog := preload("res://scripts/collection_catalog.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")
const ART_SIZE := Vector2i(248,116)
const BASE := Color("#1b1724")
const BRASS := Color("#b88c51")
const GOLD := Color("#edd198")
const WOOD := Color("#342326")
const SHADOW := Color("#16131d")
const LINEN := Color("#d7b184")
const BLUE := Color("#37576c")
const RENDERED_SCENES := {
	"home":preload("res://assets/story-sets/home.png"),
	"family_budget":preload("res://assets/story-sets/family_budget.png"),
	"library":preload("res://assets/story-sets/library.png"),
	"classroom":preload("res://assets/story-sets/classroom.png"),
	"door":preload("res://assets/story-sets/door.png"),
	"door_open":preload("res://assets/story-sets/door_open.png"),
}
static var _scene_cache: Dictionary = {}

func build(cards: Array[int], topic: String, scene: String) -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if scene in RENDERED_SCENES:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		texture = RENDERED_SCENES[scene]
		return
	var key := scene + ":" + topic + ":" + str(cards) if scene == "oracle" and not topic.is_empty() else scene
	if _scene_cache.has(key):
		texture = _scene_cache[key]
		return
	var art := Image.create_empty(ART_SIZE.x,ART_SIZE.y,false,Image.FORMAT_RGBA8)
	art.fill(BASE)
	_oracle(art,cards,topic)
	texture = ImageTexture.create_from_image(art)
	# Oracle hands can change indefinitely across lives.
	if _scene_cache.size() >= 18:
		_scene_cache.clear()
	_scene_cache[key] = texture

func _block(art: Image, x: int,y: int,w: int,h: int,color: Color) -> void:
	art.fill_rect(Rect2i(x,y,w,h),color)

func _outline(art: Image,x: int,y: int,w: int,h: int,color: Color) -> void:
	_block(art,x,y,w,1,color)
	_block(art,x,y+h-1,w,1,color)
	_block(art,x,y,1,h,color)
	_block(art,x+w-1,y,1,h,color)

func _glint(art: Image,x: int,y: int,color: Color) -> void:
	_block(art,x-2,y,5,1,color)
	_block(art,x,y-2,1,5,color)

func _oracle(art: Image,cards: Array[int],topic: String) -> void:
	for band in range(6):
		_block(art,0,band*5,248,5,BASE.lerp(Color("#382739"),float(band)/7.0))
	_block(art,0,25,248,91,WOOD)
	for line in range(8):
		_block(art,0,27+line*11,248,1,Color("#4a3031"))
		_block(art,31+line*23%155,31+line*11,45,1,Color("#3b2728"))
	_block(art,39,12,170,94,SHADOW)
	_block(art,42,14,164,88,Color("#352a43"))
	_outline(art,44,16,160,84,BRASS)
	_outline(art,47,19,154,78,Color("#65506a"))
	for corner in [Vector2i(47,19),Vector2i(200,19),Vector2i(47,96),Vector2i(200,96)]:
		_glint(art,corner.x,corner.y,GOLD)
	for i in range(3):
		var x := 58 + i*46
		var y := 29 if i == 1 else 35
		_block(art,x+2,y+3,39,56,SHADOW)
		_block(art,x,y,39,56,BRASS)
		_block(art,x+1,y+1,37,54,Color("#231d35"))
		_outline(art,x+3,y+3,33,50,Color("#66516a"))
		var index := cards[i] if not topic.is_empty() else -1
		var card_art: Image = OracleCard.artwork(index).get_image()
		card_art.convert(art.get_format())
		card_art.resize(36,54,Image.INTERPOLATE_LANCZOS)
		art.blit_rect(card_art,Rect2i(0,0,36,54),Vector2i(x+1,y+1))
	_block(art,13,59,17,3,BRASS)
	_block(art,16,52,11,7,BRASS.darkened(0.33))
	_block(art,18,32,7,20,LINEN)
	_block(art,24,32,1,20,Color("#8f6a56"))
	_block(art,21,29,1,4,SHADOW)
	_glint(art,21,26,Color("#ffc064"))
	_block(art,21,24,1,3,GOLD)
	var suit := ["growth","bonds","change","wealth"].find(topic)
	if suit >= 0:
		var prop: Image = Catalog.suit_art(suit).get_image()
		prop.convert(art.get_format())
		prop.resize(30,30,Image.INTERPOLATE_LANCZOS)
		art.blit_rect(prop,Rect2i(0,0,30,30),Vector2i(211,38))
	else:
		_block(art,213,36,21,28,BRASS)
		_block(art,214,37,19,26,Color("#4b3042"))
		_outline(art,216,39,15,22,LINEN.darkened(0.3))
		_glint(art,223,50,GOLD)
