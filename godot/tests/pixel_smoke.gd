extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var life := root.get_node("DayState")
	life.new_life()
	life.age = 17
	assert(change_scene_to_file("res://scenes/pixel_yard.tscn")==OK)
	await scene_changed
	var yard := current_scene
	var player := yard.get_node("Player") as PBTopDownPlayer
	assert(player!=null and player.sprite.sprite_frames.has_animation("walk_up"))
	var start := player.position
	Input.action_press("ui_up")
	for i in range(10):
		await physics_frame
	Input.action_release("ui_up")
	assert(player.position.y < start.y)
	player.position = Vector2(286,288)
	await scene_changed
	assert(current_scene.scene_file_path.ends_with("pixel_classroom.tscn"))
	var inside := current_scene
	var npc: Node2D = inside.friend_point
	var inside_player: PBTopDownPlayer = inside.player
	inside_player.position = npc.position + Vector2(12,0)
	inside_player._try_interact()
	await scene_changed
	await process_frame
	assert(current_scene.scene_file_path.ends_with("tarot_day.tscn"))
	assert(current_scene.dialogue.visible)
	assert(life.place=="school" and life.age==17)
	print("Pixel map smoke passed: animated movement, starter doorway, NPC proximity interaction, return to life dialogue")
	quit(0)
