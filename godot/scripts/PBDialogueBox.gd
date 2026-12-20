extends Control
class_name PBDialogueBox
## Pixel Borough 9-Slice Dialogue Box with 32x32 Portrait Socket & Typewriter Reveal

signal dialogue_finished

@export var chars_per_second: float = 42.0
@onready var speaker_label: Label = get_node_or_null("Panel/SpeakerLabel")
@onready var body_label: RichTextLabel = get_node_or_null("Panel/BodyLabel")
@onready var portrait_rect: TextureRect = get_node_or_null("Panel/PortraitRect")

var _lines: Array[String] = []
var _index: int = 0
var _accum: float = 0.0

func _ready() -> void:
	visible = false

func open_dialogue(speaker: String, lines: Array[String], portrait: Texture2D = null) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_index = 0
	if speaker_label:
		speaker_label.text = speaker
	if portrait_rect:
		portrait_rect.texture = portrait
	visible = true
	_show_current_line()

func _show_current_line() -> void:
	if body_label:
		body_label.text = _lines[_index]
		body_label.visible_characters = 0
	_accum = 0.0

func advance_line() -> void:
	if not visible:
		return
	if body_label and body_label.visible_characters < body_label.get_total_character_count():
		body_label.visible_characters = body_label.get_total_character_count()
	elif _index + 1 < _lines.size():
		_index += 1
		_show_current_line()
	else:
		visible = false
		emit_signal("dialogue_finished")

func _process(delta: float) -> void:
	if not visible or body_label == null:
		return
	if body_label.visible_characters < body_label.get_total_character_count():
		_accum += delta * chars_per_second
		body_label.visible_characters = int(_accum)

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("ui_accept"):
		return
	get_viewport().set_input_as_handled()
	advance_line()
