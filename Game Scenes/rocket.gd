extends Weapon
class_name Rocket
@export var target : Node2D
var starting_height : float = -1500
var fall_speed : float = 500

var starting_position : Vector2
var last_position : Vector2
var target_position : Vector2 = Vector2.ZERO
var exploded : bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func reset():
	if target: target_position = target.global_position
	global_position = Vector2(target_position.x,starting_height)
	starting_position = global_position
	$NoiseGenerator.play()
	set_noise()
	$Timer.start(randf_range(0.05,0.15))
	exploded = false
	$Sprite2D.visible = true
	$explosion.animation = "empty"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if exploded: return
	if target: target_position = target.global_position
	global_position.y = min(global_position.y + delta * fall_speed,target_position.y)
	set_noise()
	var progress = 1-((target_position.y - global_position.y)/(target_position.y - starting_position.y) )
	global_position.x = lerp(starting_position.x,target_position.x,progress)
	if is_equal_approx(progress,1):
		$NoiseGenerator.stop()
		$Sprite2D.visible = false
		if !exploded:
			$CPUParticles2D.emitting = true
		exploded = true
		$explosion.play("explode")
		$AudioStreamPlayer.play()
		_kill_ticks_in_area($Area2D,null,1)
	else:
		global_rotation = (last_position - global_position).angle() + PI/2
		last_position = global_position
func set_noise():
	$NoiseGenerator.pitch_scale = abs(global_position.y - target_position.y)/-starting_height + 0.1


func _on_cpu_particles_2d_finished() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
