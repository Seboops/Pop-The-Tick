extends Weapon
class_name Popper
var doMove = true
var allowPop = true
var GameManager
var removing = false
var nextWeapon : PackedScene
var coyoteClick = true

func _switch_weapon(newWeapon = GameManager.popper):
	if($AnimatedSprite2D.animation == "ReadyPop" || !doMove): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	print(spawnedWeapon.name)
	queue_free()
	

# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager = get_tree().current_scene.get_node("GameManager")


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(_delta):
	if(GameManager.lemonPower > 0 && $LemonDepleteTimer.is_stopped()): $LemonDepleteTimer.start()
		
	if(GameManager.gameOver):
		#Input.set_custom_mouse_cursor(BigCursor)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if(doMove):
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if(doMove):
		position = get_global_mouse_position()
	if($EndlagTime.time_left < 0.1 && mouseDown): coyoteClick = true
	if(mouseDown && allowPop):
		
		allowPop = false
		
		
		$PopTime.start()
		$AnimatedSprite2D.play("ReadyPop")
func _pop():
	$LemonDepleteTimer.start()
	doMove = false
	$AnimatedSprite2D.play("Pop")
	print($Area2D.get_overlapping_areas())
	print($Detector.get_collider())
	
	$miss.play()
	
	for tick in $Area2D.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop()
				$pop.play()
			
	$EndlagTime.start()
	

func _RestoreMovement():
	doMove = true
	allowPop = true
	$AnimatedSprite2D.play("Idle")
	if(removing): _switch_weapon(nextWeapon); return
	
	if(coyoteClick): 
		coyoteClick = false
		allowPop = false
		
		
		$PopTime.start()
		$AnimatedSprite2D.play("ReadyPop")

func _on_lemon_deplete():
	GameManager.lemonPower -= 1


