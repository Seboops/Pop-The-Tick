extends Node2D
class_name ChallengeBalloon
signal start_challenge
signal balloon_timeout
var health = 1
var dead = false
@onready var cam : Camera2D = get_viewport().get_camera_2d()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var rect = cam.get_viewport_rect()
	global_position.x = round(randf_range(rect.position.x + 48, rect.position.x + rect.size.x - 48))
	global_position.y = rect.position.y + rect.size.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.y -= delta * (abs(global_position.y-0)+1)
	print(global_position.y)
	balloon_timeout.emit()
	if global_position.y < cam.get_viewport_rect().position.y - 48:
		balloon_timeout.emit()
		queue_free()

func _onPop(_lemonPowerIncrease = 1, _lemonsIncrease = 0, damage = 1):
	health -= damage
	if health <= 0:
		dead = true
		$AnimatedSprite2D.play("pop")
		$"Pop Sound".play()

func _on_audio_stream_player_finished() -> void:
	start_challenge.emit()
	queue_free()
	
