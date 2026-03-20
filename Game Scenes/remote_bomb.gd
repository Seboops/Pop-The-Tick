extends Weapon
class_name RemoteBomb
@export var explosion_image : Image
var already_detonated : bool = false
var light_toggle_timer : float = 0.1
var light_toggle_time : float = 0.1

var ready_to_detonate : bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ! already_detonated:
		light_toggle_timer -= delta
		if light_toggle_timer < delta:
			light_toggle_timer += light_toggle_time
			$light.visible = !$light.visible

func detonate() -> void:
	if already_detonated: return
	$light.visible = false
	$Sprite2D.visible = false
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
