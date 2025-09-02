extends AnimatedSprite2D
@export var health = 1
var dead = false
var fireLemonJuiceIncrease = 1
var fireLemonIncrease = 0

@onready var GameManager = get_tree().current_scene.get_node("GameManager")
@export var otherEye : Node2D
# Called when the node enters the scene tree for the first time.
func _onPop(lemonPowerIncrease = 1, lemonsIncrease = 0,damage : int = 1): # bool is for pop sound
	if(health <= 0):
		return
	health -= damage
	_deathCheck(lemonPowerIncrease,lemonsIncrease)


func _deathCheck(lemonPowerIncrease = 1, lemonsIncrease = 0):
	if(health <= 0):
		dead = true
		if(otherEye.health <= 0):
			GameManager.lemons += lemonsIncrease
			GameManager.lemonPower += lemonPowerIncrease
		play("explode")

func _onFlamed(_chainAmount:int):
	health -= 0.1
	_deathCheck(fireLemonJuiceIncrease,fireLemonIncrease)
