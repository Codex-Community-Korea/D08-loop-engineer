extends PanelContainer

const LifeTheme := preload("res://scripts/life_theme.gd")
const OracleCard := preload("res://scripts/oracle_card.gd")
const EXPORT_WIDTH := 540
const EXPORT_SCALE := 2
const FRAME := Color("#725c42")

func _init() -> void:
	name = "LifeEndingCard"
	var frame := LifeTheme.box(Color("#201c19"),FRAME,16)
	frame.set_content_margin_all(24)
	add_theme_stylebox_override("panel",frame)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	add_child(stack)
	stack.add_child(_label("타로 인생기",16,LifeTheme.GOLD))
	stack.add_child(_label("%d세의 마지막 장" % DayState.age,40))
	var cause := "생애의 마지막 해" if DayState.age == DayState.LAST_AGE else "병으로 마친 생애"
	stack.add_child(_label("%d–%d · %s" % [
		DayState.BIRTH_YEAR,DayState.BIRTH_YEAR + DayState.age,cause
	],17,LifeTheme.MUTED))

	var reading := _last_reading()
	var arcana: int = reading.get("arcana",-1)
	var art := TextureRect.new()
	art.texture = OracleCard.artwork(arcana)
	art.custom_minimum_size.y = 324
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stack.add_child(art)
	if arcana >= 0:
		stack.add_child(_label("%s · %s" % [OracleCard.number(arcana),DayState.ARCANA[arcana]],24,LifeTheme.GOLD))
		stack.add_child(_label("마지막 신탁 · %d세" % reading.age,15,LifeTheme.MUTED))

	var divider := HSeparator.new()
	var rule := StyleBoxLine.new()
	rule.color = FRAME
	divider.add_theme_stylebox_override("separator",rule)
	stack.add_child(divider)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation",12)
	stack.add_child(stats)
	for stat in [
		["순자산",DayState.format_won(DayState.net_assets()),2],
		["인연 점수",str(DayState.network_points),1],
		["아이템 점수",str(DayState.item_points(DayState.catalog_counts)),1],
	]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.size_flags_stretch_ratio = stat[2]
		column.add_theme_constant_override("separation",4)
		column.add_child(_label(stat[0],15,LifeTheme.MUTED))
		column.add_child(_label(stat[1],20))
		stats.add_child(column)

static func save_png(owner: Node, path: String) -> Error:
	if DisplayServer.get_name() == "headless":
		return ERR_UNAVAILABLE
	var viewport := SubViewport.new()
	var portrait_height := roundi(EXPORT_WIDTH * 1.25 * EXPORT_SCALE)
	viewport.size = Vector2i(EXPORT_WIDTH * EXPORT_SCALE,portrait_height)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	owner.add_child(viewport)
	var matte := ColorRect.new()
	matte.color = LifeTheme.BACKGROUND
	viewport.add_child(matte)
	matte.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var card := new()
	card.custom_minimum_size.x = EXPORT_WIDTH
	viewport.add_child(card)
	card.size.x = EXPORT_WIDTH
	await owner.get_tree().process_frame
	await owner.get_tree().process_frame
	card.reset_size()
	card.scale = Vector2.ONE * EXPORT_SCALE
	var card_height := ceili(card.size.y) * EXPORT_SCALE
	viewport.size.y = maxi(portrait_height,card_height)
	card.position.y = (viewport.size.y-card_height) * 0.5
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	viewport.queue_free()
	return ERR_CANT_CREATE if picture == null or picture.is_empty() else picture.save_png(path)

func _last_reading() -> Dictionary:
	for index in range(DayState.history.size()-1,-1,-1):
		var reading: Dictionary = DayState.history[index]
		var cards: Array = reading.get("cards",[])
		if cards.is_empty():
			continue
		var arcana: int = DayState.ARCANA.find(cards.back())
		if arcana >= 0:
			return {"age":int(reading.age),"arcana":arcana}
	return {}

func _label(value: String, font_size: int, color := LifeTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.language = "ko"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font",LifeTheme.HEADING if font_size >= 20 else LifeTheme.BODY)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	return label
