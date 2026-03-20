extends Tick
var squash_stretch_cycle : float
var time_until_pop : float = 10
const starting_time_until_pop : float = 10
var amount_of_ticks_to_spawn : float = 20

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _preprocessPostDeathCheck(delta):
	$AnimatedSprite2D/Sprite2D.visible = !dead
	if !dead:
		squash_stretch_cycle += delta*18
		time_until_pop -= delta
		
		squash_stretch_cycle = fmod(squash_stretch_cycle,2*PI)
		scale = Vector2.ONE + (Vector2.from_angle(squash_stretch_cycle)-Vector2(1,1))*0.1
		var crack_sprite = $AnimatedSprite2D/Sprite2D
		crack_sprite.frame = clamp(remap(time_until_pop,starting_time_until_pop,0,0,crack_sprite.hframes-1),0,crack_sprite.hframes-1) 
		
		if time_until_pop <= 0:
			spawn_ticks()
func _move(delta):
	pass
func spawn_ticks():
	$break_sound.play()
	$explode_particles.emitting = true
	dead=true
	$AnimatedSprite2D.visible = false
	
	GameManager._spawnTick(global_position,[GameManager.TICKS.NORMAL],amount_of_ticks_to_spawn)

func _on_explode_particles_finished() -> void:
	queue_free()
