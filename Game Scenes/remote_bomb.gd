extends Weapon
class_name RemoteBomb
@export var explosion_image : Image
var already_detonated : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func detonate() -> void:
	if already_detonated: return
	already_detonated = true
	_kill_ticks_in_area($Area2D,null)
	$AudioStreamPlayer.play()
	for table_top in get_tree().get_nodes_in_group("TableTop"):
		if table_top is TableTop:
			var tex : Image = explosion_image #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
			table_top.stampImage(tex,global_position,global_rotation,Vector2(0.2,0.2)*$Area2D.scale)
	$CPUParticles2D.emitting = true


func _on_cpu_particles_2d_finished() -> void:
	queue_free()
