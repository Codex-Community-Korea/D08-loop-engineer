extends TextureRect

const OracleCard := preload("res://scripts/oracle_card.gd")
const ART_SIZE := Vector2i(248,116)
const BASE := Color("#1b1724")
const BRASS := Color("#b88c51")
const GOLD := Color("#edd198")
const WOOD := Color("#342326")
const SHADOW := Color("#16131d")
const LINEN := Color("#d7b184")
const BLUE := Color("#37576c")
static var _scene_cache: Dictionary = {}

func build(cards: Array[int], show_faces: bool, scene: String) -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := scene + ":" + str(cards) if scene == "oracle" and show_faces else scene
	if _scene_cache.has(key):
		texture = _scene_cache[key]
		return
	var art := Image.create_empty(ART_SIZE.x,ART_SIZE.y,false,Image.FORMAT_RGBA8)
	art.fill(BASE)
	match scene:
		"door": _door(art)
		"shop": _shop(art)
		_: _oracle(art,cards,show_faces)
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

func _oracle(art: Image,cards: Array[int],show_faces: bool) -> void:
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
		var index := cards[i] if show_faces else -1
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
	_block(art,215,38,21,30,SHADOW)
	_block(art,213,36,21,28,BRASS)
	_block(art,214,37,19,26,Color("#4b3042"))
	_outline(art,216,39,15,22,LINEN.darkened(0.3))
	_glint(art,223,50,GOLD)

func _door(art: Image) -> void:
	art.fill(Color("#342d37"))
	for row in range(7):
		for col in range(9):
			var x := col*31 - (row%2)*15
			_block(art,x,row*13,30,12,Color("#4c4249").lightened(float((row*7+col*11)%6)*0.023))
	_block(art,0,89,248,27,Color("#4b414a"))
	for i in range(6):
		_block(art,0,92+i*5,248,1,Color("#584b50"))
	_block(art,92,8,65,88,SHADOW)
	_block(art,96,11,57,81,BLUE.darkened(0.25))
	_block(art,99,13,51,78,BLUE)
	_outline(art,101,15,47,73,Color("#76909b"))
	for y in [21,52]:
		_block(art,106,y,36,24,BLUE.darkened(0.25))
		_outline(art,107,y+1,34,22,BLUE.lightened(0.22))
	_block(art,140,47,5,3,BRASS)
	_block(art,143,47,2,1,GOLD)
	_block(art,89,90,71,4,Color("#887377"))
	_block(art,81,94,88,3,Color("#68565e"))
	_block(art,166,72,32,22,Color("#886243"))
	_block(art,168,74,28,17,Color("#aa7d56"))
	_block(art,178,73,5,18,LINEN)
	_block(art,166,70,32,3,Color("#bf9165"))
	_block(art,77,13,5,12,BRASS)
	_glint(art,79,21,GOLD)

func _shop(art: Image) -> void:
	art.fill(Color("#26242a"))
	_block(art,0,74,248,42,WOOD)
	_block(art,0,74,248,3,Color("#785048"))
	_block(art,82,12,125,54,Color("#634940"))
	_outline(art,84,14,121,50,BRASS.darkened(0.20))
	for i in range(6):
		var x := 94+i*17
		_block(art,x,20+i%2*6,2,30-i%2*7,Color("#22202a"))
		_block(art,x-3,19+i%2*6,8,6,Color("#a99981"))
		_block(art,x-2,46,6,9,Color("#96664c"))
	_block(art,122,83,61,20,SHADOW)
	_block(art,119,80,62,19,LINEN.darkened(0.23))
	_block(art,124,82,52,14,LINEN)
	for line in range(3):
		_block(art,129,85+line*3,31+line*2,1,Color("#776056"))
	_block(art,87,83,12,10,BRASS.darkened(0.4))
	_block(art,91,80,12,10,BRASS)
	_block(art,94,82,6,1,GOLD)
	_block(art,14,18,42,38,Color("#1a151e"))
	_block(art,17,21,36,32,Color("#465865"))
	_block(art,33,21,2,32,Color("#1a151e"))
	_block(art,17,35,36,2,Color("#1a151e"))
