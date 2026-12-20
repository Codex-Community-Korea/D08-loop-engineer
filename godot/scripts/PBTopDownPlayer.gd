extends CharacterBody2D
class_name PBTopDownPlayer
## Pixel Borough 4-Direction Top-Down Player Controller (Godot 4)

signal interacted(target: Node)

@export var move_speed: float = 72.0
@export var interact_distance: float = 20.0
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

var facing: Vector2 = Vector2.DOWN
var facing_name: String = "down"

func _physics_process(_delta: float) -> void:
	var input_vec := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_vec != Vector2.ZERO:
		velocity = input_vec.normalized() * move_speed
		facing = input_vec.normalized()
		if abs(input_vec.x) > abs(input_vec.y):
			facing_name = "right" if input_vec.x > 0 else "left"
		else:
			facing_name = "down" if input_vec.y > 0 else "up"
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("walk_" + facing_name):
			sprite.play("walk_" + facing_name)
	else:
		velocity = Vector2.ZERO
		if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("idle_" + facing_name):
			sprite.play("idle_" + facing_name)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_try_interact()

func _try_interact() -> void:
	for npc in get_tree().get_nodes_in_group("pb_interactable"):
		if npc is Node2D and global_position.distance_to(npc.global_position) <= interact_distance:
			if npc.has_method("interact"):
				npc.interact(self)
			emit_signal("interacted", npc)
			return
