extends Tick
var isSplitting = false
@onready var topSpawnPos = $TopTickSpawnPosition
@onready var bottomSpawnPos = $BottomTickSpawnPosition
var splitterTickObject = "res://Ticks/splitterTick.tscn"




func _on_split_timer_timeout() -> void:
	if dead: return
	
	if get_node_or_null("Area2D") != null:
		$Area2D.process_mode = Node.PROCESS_MODE_DISABLED
		$AnimatedSprite2D.play("duplicate")


func _on_animated_sprite_2d_animation_finished() -> void:
	if $AnimatedSprite2D.animation == "duplicate":
		_duplicate()
		

func _duplicate():
	var topTick : Tick = (load(splitterTickObject) as PackedScene).instantiate()
	get_tree().current_scene.add_child.call_deferred(topTick)
	var bottomTick : Tick = (load(splitterTickObject) as PackedScene).instantiate()
	get_tree().current_scene.add_child.call_deferred(bottomTick)
	topTick.do_not_initialize_position = true
	bottomTick.do_not_initialize_position = true
	topTick.global_position = topSpawnPos.global_position
	topTick.global_rotation = global_rotation
	bottomTick.global_position = bottomSpawnPos.global_position
	bottomTick.global_rotation = global_rotation
	topTick.scale = scale
	bottomTick.scale = scale
	#topTick.targetPosition = targetPosition
	#bottomTick.targetPosition = targetPosition
	
	queue_free()
