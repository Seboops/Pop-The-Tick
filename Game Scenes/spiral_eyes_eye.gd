extends Sprite2D
class_name SpiralEyesEyeball
var health : int = 8
var max_health : int = 8
var dead : bool = false
var time_until_blink : float = 5
var hit_animation_time : float = 0
@onready var base = $base
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	$AnimationPlayer.animation_finished.connect(on_animation_finished)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_until_blink -= delta
	if time_until_blink <= 0:
		$AnimationPlayer.play("blink")
	base.modulate.r = move_toward(base.modulate.r,1,delta*80)
	base.modulate.g = move_toward(base.modulate.g,1,delta*80)
	base.modulate.b = move_toward(base.modulate.b,1,delta*80)
	
	scale = Vector2(1,1) + (Vector2.from_angle(hit_animation_time*18) * hit_animation_time)
	hit_animation_time = maxf(0,hit_animation_time - delta)

func _onPop(_lemonJuiceIncrease = 1, _lemonsIncrease = 0, damage = 1):
	hit_animation_time += 0.5
	print("an eye was popped")
	health -= damage
	if health <= 0:
		dead = true
	else:
		base.modulate = Color(18.892, 18.892, 18.892, 1.0)
		$"Pop Sound".play()

func on_animation_finished(name : String):
	time_until_blink = (health/max_health)*5
	if dead:
		$AnimationPlayer.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		$AnimationPlayer.speed_scale = (max_health/max(health,0.1))
