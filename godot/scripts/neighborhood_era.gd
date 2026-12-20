extends Node2D

const TOWN_PROPS := preload("res://assets/neighborhood/tiny-town-tiles.png")
const URBAN_PROPS := preload("res://assets/neighborhood/urban-tiles.png")
const PALETTES := {
	1990: ["#be9976","#8c5036","#c6b487","#49636a",2],
	2000: ["#c6b4a3","#935c48","#ddd0b1","#52737a",4],
	2010: ["#d1c9ba","#727d83","#ddc49b","#54798a",5],
	2020: ["#c4c3bb","#506473","#bea98e","#537e8c",6],
	2030: ["#b9c7b6","#5b7666","#d1cbb0","#4f8281",6],
	2040: ["#c7cec3","#637d7d","#b8cba9","#527d88",7],
	2050: ["#c4d1c5","#457879","#bfcdbd","#557f92",7],
	2060: ["#d4d5c3","#66857c","#b6c9ba","#426e83",8],
	2070: ["#b9d0c6","#50797f","#d1d7bf","#4d7e91",8],
}

var decade := 1990
var housing := ""

func _draw() -> void:
	var palette: Array = PALETTES[decade]
	var plaster := Color(palette[0])
	var roof := Color(palette[1])
	var stone := Color(palette[2])
	var window := Color(palette[3])
	var floors: int = palette[4]
	if decade >= 2000:
		_facade(Rect2i(28,54,101,69),plaster,roof,window,3 if decade >= 2030 else 2)
		_facade(Rect2i(214,50,96,69),stone,roof,window,3 if decade >= 2020 else 2)
		_facade(Rect2i(29,230,97,112),plaster,roof,window,floors)
		_facade(Rect2i(208,299,98,48),stone,roof,window,1)
		for x in range(147,184,7):
			_tile(Rect2i(x,149,4,23),Color("#ded7b2"))
		for y in range(318,350,7):
			_tile(Rect2i(186,y,4,4),Color("#a8b698"))
	if decade >= 2010:
		# A bus bay and marked crosswalk are shared by the redeveloped blocks.
		_tile(Rect2i(212,150,54,9),Color("#8f846d"))
		_tile(Rect2i(221,149,32,7),Color("#547881"))
		_tile(Rect2i(227,150,20,2),Color("#b6d0c9"))
		for x in range(149,184,7):
			_tile(Rect2i(x,359,4,24),Color("#ded7b2"))
	if decade >= 2020:
		for y in [67,88,109,202,222,242,262,283]:
			_tile(Rect2i(189,y,3,11),Color("#b4a96d"))
	if decade >= 2030:
		_tile(Rect2i(211,275,92,7),Color("#5d7951"))
		for x in range(214,302,12):
			_tile(Rect2i(x,276,6,4),Color("#a5a76f"))
	if decade >= 2040:
		_solar_roof(Vector2i(36,232))
		_solar_roof(Vector2i(221,51))
	if decade >= 2060:
		_solar_roof(Vector2i(40,54))
		_tile(Rect2i(195,180,6,95),Color("#839a70"))
		_tile(Rect2i(315,180,6,95),Color("#839a70"))
	_prop(TOWN_PROPS,5,Vector2i(4,398),Color("#b3ab8c"))
	_prop(TOWN_PROPS,95,Vector2i(311,120),Color("#c6b293"))
	if decade >= 2000:
		_prop(URBAN_PROPS,166,Vector2i(208,150),Color("#c9bc9c"))
		_prop(URBAN_PROPS,247,Vector2i(270,171),Color("#baaf9e"))
	if decade >= 2020:
		_prop(URBAN_PROPS,469,Vector2i(191,389),Color("#a9a995"))
	if decade >= 2040:
		_prop(URBAN_PROPS,304,Vector2i(190,415),Color("#b6bd9d"))
	# The same branch survives redevelopment. Its counter is inside the bank scene.
	_facade(Rect2i(219,390,87,40),stone,roof,window,1)
	for x in [229,246,268,286]:
		_tile(Rect2i(x,407,3,16),stone.lightened(0.24))
	if housing != "":
		_tile(Rect2i(68,332,22,12),Color("#665447"))
		_tile(Rect2i(71,334,16,8),Color("#e5bd75"))

func _facade(bounds: Rect2i, wall: Color, roof: Color, window: Color, floors: int) -> void:
	var x := bounds.position.x
	var y := bounds.position.y
	var w := bounds.size.x
	var h := bounds.size.y
	_tile(Rect2i(x-2,y-2,w+5,h+6),Color("#605a45"))
	_tile(bounds,wall)
	_tile(Rect2i(x,y,w,9),roof)
	_tile(Rect2i(x,y+8,w,2),roof.darkened(0.22))
	var spacing: int = maxi(8,(h-24) / floors)
	for level in range(floors):
		var row := y + 12 + level*spacing
		for col in range(x+7,x+w-10,15):
			_tile(Rect2i(col,row,10,mini(6,spacing-2)),window)
			_tile(Rect2i(col+1,row+1,4,2),window.lightened(0.32))
	_tile(Rect2i(x+w/2-7,y+h-13,14,13),roof.darkened(0.28))
	_tile(Rect2i(x+w/2-10,y+h,w/4,2),wall.lightened(0.20))

func _solar_roof(point: Vector2i) -> void:
	for x in range(0,35,9):
		_tile(Rect2i(point+Vector2i(x,0),Vector2i(8,6)),Color("#385361"))
		_tile(Rect2i(point+Vector2i(x+1,1),Vector2i(6,1)),Color("#789aa6"))

func _tile(bounds: Rect2i,color: Color) -> void:
	draw_rect(Rect2(bounds),color)

func _prop(atlas: Texture2D,id: int,position: Vector2i,tint: Color) -> void:
	var columns := atlas.get_width() / 16
	var source := Rect2(id % columns * 16,id / columns * 16,16,16)
	draw_texture_rect_region(atlas,Rect2(Vector2(position),Vector2(16,16)),source,tint)
