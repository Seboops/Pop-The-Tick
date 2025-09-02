extends Node2D
class_name ComboLevelIndicator
@export var comboLevel : int
var comboColors : Array[Color] = [Color.RED,Color.SKY_BLUE,Color.SEA_GREEN,Color.ORANGE,Color.MEDIUM_PURPLE,Color.SANDY_BROWN,Color.GOLD]
var rainbowColors : Array[Color] = [Color.RED,Color.ORANGE,Color.GOLD,Color.FOREST_GREEN,Color.ROYAL_BLUE,Color.INDIGO]
var timer : float = 0
var velocity = -50
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Label.text = str(comboLevel)
	timer += delta
	if comboLevel < comboColors.size() - 1:
		$Label.modulate = comboColors[comboLevel - 1]
	else:
		$Label.modulate = rainbowColors[fmod(timer*20,rainbowColors.size())]
	position.y += velocity * delta
	velocity += delta * 980 * 0.5
	if timer > 1:
		queue_free()
