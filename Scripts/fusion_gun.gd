extends Weapon
@onready var ShockTimer1 = $ShockTimer
@onready var ShockTimer2 = $ShockTimer
@onready var ShockTimer3 = $ShockTimer

var charging
var removing

var minTimerLength = 1
var maxTimerLength = 5
var lemonsIncrease
# Called when the node enters the scene tree for the first time.
func _ready():
	ShockTimer1.start(randf_range(minTimerLength,maxTimerLength))
	ShockTimer2.start(randf_range(minTimerLength,maxTimerLength))
	ShockTimer3.start(randf_range(minTimerLength,maxTimerLength))
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	charging = mouseDown
	position = get_global_mouse_position()




func _shock():
	var theTick : Node2D
	for tick in $Area2D.get_overlapping_areas():
		if(!tick.get_parent().dead): 
			tick.get_parent()._onPop(0,lemonsIncrease)
			$shockSound.play()
			theTick = tick.get_parent()
			break
	
	if(!theTick): return
	
	var lightning : Sprite2D
	lightning = $lightning
	
	$lightning.position = [$leftSpoke,$midSpoke,$rightSpoke].pick_random().position
	$lightning.look_at(theTick.position)
	$lightning.scale.x = ($lightning.global_position - theTick.global_position).length() / lightning.texture.get_width() 



func _on_shockTimer1_timeout():
	ShockTimer1.start(randf_range(minTimerLength,maxTimerLength))
	_shock()


func _on_shockTimer2_timeout():
	ShockTimer2.start(randf_range(minTimerLength,maxTimerLength))
	_shock()


func _on_shockTimer3_timeout():
	ShockTimer3.start(randf_range(minTimerLength,maxTimerLength))
	_shock()

func _switch_weapon(newWeapon):
	
	var spawnedWeapon = newWeapon.instantiate()
	get_parent().add_child.call_deferred(spawnedWeapon)
	removing = true
	queue_free()
	
