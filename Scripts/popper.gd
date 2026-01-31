extends Weapon
class_name Popper
var doMove = true
var allowPop = true
var removing = false
var nextWeapon : PackedScene
var coyoteClick = false
@export var depletesOverTime : bool = true
@export var normalEndlagTime = 0.5

func _ready() -> void:
	if depletesOverTime:
		$LemonDepleteTimer.start()

func _switch_weapon(newWeapon = GameManager.popper):
	if($AnimatedSprite2D.animation == "ReadyPop" || !doMove): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	print(spawnedWeapon.name)
	queue_free()
	




# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(_delta):
	$EndlagTime.wait_time = normalEndlagTime * pow((1/1.1),GameManager.upgradeLevels[UpgradeInfoClass.UPGRADES.POPPER_COOLDOWN_DECREASE])
	if get_node_or_null("Ring") != null:
		$Ring.scale = Vector2.ONE * ($PopTime.time_left + 0.14)
		$Ring.modulate.a = (0.6 - $PopTime.time_left) * 2
		$Ring.visible = !$PopTime.is_stopped()
	if(GameManager.gameOver):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if(doMove):
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		Input.set_custom_mouse_cursor(GameManager.SmallCursor)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if(doMove):
		position = get_global_mouse_position()
	if($EndlagTime.time_left < 0.1 && mouseDown && !$EndlagTime.is_stopped()): coyoteClick = true
	if(mouseDown && allowPop && !coyoteClick):
		
		allowPop = false
		
		$PopTime.start()
		$AnimatedSprite2D.play("ReadyPop")
func _pop():
	if depletesOverTime:
		$LemonDepleteTimer.start()
	else:
		_on_lemon_deplete()
	doMove = false
	$AnimatedSprite2D.play("Pop")
	print($Area2D.get_overlapping_areas())
	print($Detector.get_collider())
	
	$miss.play()
	
	_kill_ticks_in_area($Area2D,$pop)
	#for tick in $Area2D.get_overlapping_areas():
		#if(tick != null):
			#if(tick.get_parent().dead == false):
				#tick.get_parent()._onPop()
				#$"SFX Spawner".random_pitch_play_node_settings()
	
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
	GameManager._increase_lemon_juice(-1)
