extends Control

const Card := preload("res://scripts/oracle_card.gd")
const LifeTheme := preload("res://scripts/life_theme.gd")
const TURN := preload("res://scripts/tarot_card_turn.gdshader")
const CARD_SIZE := Vector2(88,132)
const REST_SCALE := Vector2(1.0,0.86)
const REVEAL_SCALE := Vector2(1.48,1.48)

var _faces: Array[TextureRect] = []
var _buttons: Array[Button] = []
var _cards: Array[int] = []
var _picked: Array[int] = []
var _pick: Callable
var _complete: Callable
var _caption: Label
var _playing := false
var _cursor := 0
var _previous: Button
var _next: Button
var _choose: Button
var _reveal_mat: ColorRect
var _reveal_title: Label

func deal(cards: Array[int], selected: Array[int], pick: Callable, caption: Label, complete: Callable) -> void:
	custom_minimum_size.y = 264+LifeTheme.touch_height(get_window().size)
	_cards = cards.duplicate()
	_picked = selected.duplicate()
	_pick = pick
	_caption = caption
	_complete = complete
	_cursor = _cards.size()/2
	for slot in range(_cards.size()):
		var card := Button.new()
		card.name = "Card%d" % slot
		card.flat = true
		card.accessibility_name = "%d번째 카드" % (slot+1)
		card.pressed.connect(_pick_slot.bind(slot))
		add_child(card)
		var face := TextureRect.new()
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_SCALE
		face.mouse_filter = MOUSE_FILTER_IGNORE
		face.texture = Card.artwork(_cards[slot] if slot in _picked else -1)
		var turn := ShaderMaterial.new()
		turn.shader = TURN
		turn.set_shader_parameter("card_size",CARD_SIZE)
		face.material = turn
		card.add_child(face)
		face.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		_buttons.append(card)
		_faces.append(face)
	_add_navigation()
	_reveal_mat = ColorRect.new()
	_reveal_mat.color = Color("#171614ee")
	_reveal_mat.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_reveal_mat.mouse_filter = MOUSE_FILTER_IGNORE
	_reveal_mat.z_index = 2
	_reveal_mat.hide()
	add_child(_reveal_mat)
	_reveal_title = Label.new()
	_reveal_title.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_reveal_title.offset_top = 216
	_reveal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reveal_title.add_theme_font_override("font",LifeTheme.HEADING)
	_reveal_title.add_theme_font_size_override("font_size",26)
	_reveal_title.add_theme_color_override("font_color",LifeTheme.GOLD)
	_reveal_title.z_index = 4
	_reveal_title.hide()
	add_child(_reveal_title)
	resized.connect(_arrange)
	_update_caption()
	_animate_deal.call_deferred()

func _add_navigation() -> void:
	var controls := HBoxContainer.new()
	controls.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	controls.offset_left = 12
	controls.offset_right = -12
	controls.offset_top = -LifeTheme.touch_height(get_window().size)-12.0
	controls.offset_bottom = -12
	controls.add_theme_constant_override("separation",8)
	add_child(controls)
	_previous = Button.new()
	_previous.text = "‹"
	_previous.accessibility_name = "이전 카드"
	_previous.tooltip_text = "이전 카드"
	_previous.pressed.connect(_move_cursor.bind(-1))
	controls.add_child(_previous)
	_choose = Button.new()
	_choose.size_flags_horizontal = SIZE_EXPAND_FILL
	_choose.pressed.connect(func() -> void: _pick_slot(_cursor))
	controls.add_child(_choose)
	_next = Button.new()
	_next.text = "›"
	_next.accessibility_name = "다음 카드"
	_next.tooltip_text = "다음 카드"
	_next.pressed.connect(_move_cursor.bind(1))
	controls.add_child(_next)
	for button: Button in [_previous,_choose,_next]:
		button.custom_minimum_size.x = 48

func _move_cursor(direction: int) -> void:
	_cursor = clampi(_cursor+direction,0,_cards.size()-1)
	_arrange()
	_update_navigation()

func _update_navigation() -> void:
	var selected := _cursor in _picked
	_choose.text = "%d번 카드 · %s" % [_cursor+1,"선택됨" if selected else "뽑기"]
	_choose.disabled = _playing or selected
	_previous.disabled = _playing or _cursor == 0
	_next.disabled = _playing or _cursor == _cards.size()-1

func _layout_for(slot: int) -> Vector2:
	var across := _fan_position(slot)
	var span := maxf(0.0,size.x-124.0)
	var raised := 18.0 if slot in _picked or slot == _cursor else 0.0
	return Vector2((size.x-CARD_SIZE.x)*0.5+across*span*0.5,38.0+across*across*35.0-raised)

func _fan_position(slot: int) -> float:
	return float(slot)*2.0/maxi(1,_cards.size()-1)-1.0

func _rest_turn(slot: int) -> float:
	return _fan_position(slot)*0.28

func _arrange() -> void:
	if _playing:
		return
	for slot in range(_buttons.size()):
		var card := _buttons[slot]
		card.size = CARD_SIZE
		card.pivot_offset = CARD_SIZE*0.5
		card.position = _layout_for(slot)
		card.scale = REST_SCALE
		card.rotation_degrees = _fan_position(slot)*24.0
		_faces[slot].material.set_shader_parameter("turn",_rest_turn(slot))

func _animate_deal() -> void:
	_arrange()
	_playing = true
	_update_navigation()
	var spread := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for slot in range(_buttons.size()):
		var card := _buttons[slot]
		card.disabled = true
		card.modulate.a = 0.0
		card.position = Vector2((size.x-CARD_SIZE.x)*0.5,75)
		card.rotation_degrees = 0.0
		var delay := slot*0.018
		spread.tween_property(card,"position",_layout_for(slot),0.36).set_delay(delay)
		spread.tween_property(card,"rotation_degrees",_fan_position(slot)*24.0,0.36).set_delay(delay)
		spread.tween_property(card,"modulate:a",1.0,0.18).set_delay(delay)
	spread.finished.connect(_unlock,CONNECT_ONE_SHOT)

func _pick_slot(slot: int) -> void:
	if _playing or slot in _picked or not _pick.call(slot):
		return
	_playing = true
	_cursor = slot
	_picked.append(slot)
	_update_navigation()
	for button in _buttons:
		button.disabled = true
	var card := _buttons[slot]
	var material: ShaderMaterial = _faces[slot].material
	card.z_index = 3
	_reveal_mat.modulate.a = 0.0
	_reveal_mat.show()
	_reveal_title.modulate.a = 0.0
	var flip := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	flip.tween_property(card,"position",Vector2((size.x-CARD_SIZE.x)*0.5,46.0),0.27)
	flip.parallel().tween_property(card,"rotation_degrees",0.0,0.27)
	flip.parallel().tween_property(card,"scale",REVEAL_SCALE,0.27)
	flip.parallel().tween_property(material,"shader_parameter/turn",PI/2.0,0.27)
	flip.parallel().tween_property(_reveal_mat,"modulate:a",1.0,0.27)
	flip.tween_callback(func() -> void:
		var arcana := _cards[slot]
		material.set_shader_parameter("turn",-PI/2.0)
		_faces[slot].texture = Card.artwork(arcana)
		_reveal_title.text = "%s · %s" % [Card.number(arcana),DayState.ARCANA[arcana]]
		_reveal_title.show()
		_update_caption()
	)
	flip.tween_property(material,"shader_parameter/turn",0.0,0.25)
	flip.parallel().tween_property(_reveal_title,"modulate:a",1.0,0.18)
	flip.tween_interval(0.60)
	if _picked.size() < 3:
		flip.tween_property(card,"position",_layout_for(slot),0.22)
		flip.parallel().tween_property(card,"scale",REST_SCALE,0.22)
		flip.parallel().tween_property(card,"rotation_degrees",_fan_position(slot)*24.0,0.22)
		flip.parallel().tween_property(material,"shader_parameter/turn",_rest_turn(slot),0.22)
		flip.parallel().tween_property(_reveal_mat,"modulate:a",0.0,0.22)
		flip.parallel().tween_property(_reveal_title,"modulate:a",0.0,0.16)
	flip.finished.connect(_finish_flip.bind(slot),CONNECT_ONE_SHOT)

func _finish_flip(slot: int) -> void:
	_buttons[slot].z_index = 0
	_reveal_mat.hide()
	_reveal_title.hide()
	if _picked.size() == 3:
		_complete.call()
	else:
		_unlock()

func _unlock() -> void:
	_playing = false
	_arrange()
	_update_navigation()
	for slot in range(_buttons.size()):
		_buttons[slot].disabled = slot in _picked

func _update_caption() -> void:
	if DayState.age == 0 and not _picked.is_empty():
		_caption.text = "첫 카드 · 기숙사 지원 최대 %s    %d / 3" % [DayState.format_won(DayState.opening_card_support()),_picked.size()]
	else:
		_caption.text = "카드 세 장을 고르세요 · %d / 3" % _picked.size()
