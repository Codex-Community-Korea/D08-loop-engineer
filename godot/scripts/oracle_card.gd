extends Button

const GOLD := Color("#cba674")
const SHADOW := Color("#24221f")
const DECK_PATH := "res://assets/tarot/deck.webp"
const CARD_SIZE := Vector2i(240,360)
const BACK_INDEX := 22
static var _deck: Texture2D
static var _art: Dictionary = {}

static func number(index: int) -> String:
	return ["0","I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV","XV","XVI","XVII","XVIII","XIX","XX","XXI"][index]

static func artwork(index: int) -> Texture2D:
	var slot := BACK_INDEX if index < 0 else index
	if not _art.has(slot):
		if _deck == null:
			_deck = load(DECK_PATH) as Texture2D
		var card := AtlasTexture.new()
		card.atlas = _deck
		card.region = Rect2(Vector2i(slot % 5,slot / 5) * CARD_SIZE,CARD_SIZE)
		card.filter_clip = true
		_art[slot] = card
	return _art[slot]

func configure(index: int, caption: String, selected: bool) -> void:
	custom_minimum_size.y = 166.0
	set_meta("touch_height",166.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle_mode = true
	set_pressed_no_signal(selected)
	tooltip_text = caption
	accessibility_name = caption
	var border := StyleBoxFlat.new()
	border.bg_color = SHADOW
	border.border_color = Color("#453d34")
	border.set_border_width_all(1)
	border.set_corner_radius_all(7)
	for style in ["normal","disabled"]:
		add_theme_stylebox_override(style,border)
	var lit := border.duplicate() as StyleBoxFlat
	lit.bg_color = Color("#342e26")
	lit.border_color = GOLD
	for style in ["hover","pressed"]:
		add_theme_stylebox_override(style,lit)

	var face := VBoxContainer.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(face)
	var emblem := TextureRect.new()
	emblem.texture = artwork(index)
	emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size = Vector2(0,134)
	face.add_child(emblem)
	var label := Label.new()
	label.text = "%s  %s" % [number(index),caption]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color",Color("#f4dfb9"))
	label.add_theme_font_size_override("font_size",15)
	face.add_child(label)
