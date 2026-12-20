extends Node2D
class_name PixelTalkPoint

signal chosen
func _ready() -> void:
	add_to_group("pb_interactable")

func interact(_player: Node) -> void:
	chosen.emit()
