extends Weapon
class_name AeroNeedle
var doMove = true
var allowPop = true
var removing = false
var nextWeapon : PackedScene
var coyoteClick = false
var timerForWait = 0.0
var timerForCooldown = 0.0

var mouseJustDown = false
var shattered = false
func _switch_weapon(newWeapon = GameManager.popper, force = false):
	if !force:
		if($AnimatedSprite2D.animation == "ReadyPop" || !doMove || shattered): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	print(spawnedWeapon.name)
	queue_free()
	




# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta):
	if shattered: return
	if(GameManager.lemonPower > 0 && $LemonDepleteTimer.is_stopped()): $LemonDepleteTimer.start()
		
	if timerForCooldown > 0:
		timerForCooldown -= delta
		if timerForCooldown <= 0:
			_RestoreMovement()
	if timerForWait > 0:
		timerForWait -= delta
		if timerForWait <= 0:
			_pop()
	if(GameManager.gameOver):
		#Input.set_custom_mouse_cursor(BigCursor)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if(doMove):
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		Input.set_custom_mouse_cursor(GameManager.SmallCursor)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if(doMove):
		position = get_global_mouse_position()
	#if($EndlagTime.time_left < 0.1 && mouseDown && !$EndlagTime.is_stopped()): coyoteClick = true
	if(mouseJustDown && allowPop && !coyoteClick):
		
		allowPop = false
		
		
		timerForWait = 0.04
		$AnimatedSprite2D.play("ReadyPop")
	mouseJustDown = false
func _pop():
	$LemonDepleteTimer.start()
	doMove = false
	$AnimatedSprite2D.play("Pop")
	print($Area2D.get_overlapping_areas())
	print($Detector.get_collider())
	
	$miss.play()
	
	var amountOfTicks = 0 
	for tick in $Area2D.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop()
				$pop.play()
				amountOfTicks += 1
	if amountOfTicks <= 0:
		shatter()
	
	timerForCooldown = 0.04
	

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

func shatter():
	shattered = true
	Input.set_custom_mouse_cursor(GameManager.BigCursor)
	if GameManager.weaponButtonContainer.get_node("AeroNeedleButton"):
		GameManager.weaponButtonContainer.get_node("AeroNeedleButton").isDisabled = true
	$AnimatedSprite2D.visible = false
	$Break.emitting = true
	$Fin.emitting = true
	$Fin2.emitting = true
	$Fin3.emitting = true
	$Shatter.play()
	$TimeToDie.start()

func shatterSwitchWeapon():
	_switch_weapon(GameManager.popper,true)

func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if(event.is_pressed()):
			mouseJustDown = true
