extends Area2D
class_name PBZonePortal
## Seamless Doorway / Trail Zone Transition Trigger (Godot 4)

@export_file("*.tscn") var target_scene: String = ""
@export var spawn_tag: String = "default"
var _transitioning := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body is PBTopDownPlayer and target_scene != "" and not _transitioning:
		_transitioning = true
		var sm = get_node_or_null("/root/PBSaveManager")
		if sm:
			sm.pending_spawn_tag = spawn_tag
		get_tree().change_scene_to_file.call_deferred(target_scene)
