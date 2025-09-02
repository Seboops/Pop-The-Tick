extends Control
class_name LimeHealthBar
var secondsUntilShakeMovement : float = 0
var health = 4
var maxHealth = 4
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	health = clamp(health,-1,maxHealth)
	secondsUntilShakeMovement -= delta
	if secondsUntilShakeMovement <= 0:
		$Healthbar.position = Vector2(randf_range(-1,1),randf_range(-1,1)) * (maxHealth - health)
	secondsUntilShakeMovement = fposmod(secondsUntilShakeMovement,0.025)
	
	$Healthbar.frame = clamp(health,0,maxHealth)
func on_hurt():
	$Healthbar/HurtSound.play()
