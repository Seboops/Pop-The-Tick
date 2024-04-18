extends AnimatedSprite2D
@export var health = 1
var dead = false
@onready var GameManager = get_tree().current_scene.get_node("GameManager")
@export var otherEye : Node2D
# Called when the node enters the scene tree for the first time.
func _onPop(lemonPowerIncrease = 1, lemonsIncrease = 0): # bool is for pop sound
	if(health == 0):
		return
	health -= 1
	
	if(health <= 0):
		dead = true
		if(otherEye.health <= 0):
			GameManager.lemons += lemonsIncrease
			GameManager.lemonPower += lemonPowerIncrease
		play("explode")
	
func _onFlamed():
	_onPop()
