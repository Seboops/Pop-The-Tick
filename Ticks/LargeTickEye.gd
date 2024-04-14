extends AnimatedSprite2D
@export var health = 1
var dead = false
# Called when the node enters the scene tree for the first time.
func _onPop():
	if(health == 0):
		return
	health -= 1
	
	if(health <= 0):
		dead = true
		play("explode")
	
func _onFlamed():
	_onPop()
