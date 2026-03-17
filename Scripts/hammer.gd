extends Weapon
var doMove = true
var allowPop = true
var removing = false
var nextWeapon : PackedScene
var coyoteClick = false
@onready var popTimer = $PopTime
@onready var endlagTimer = $EndlagTime
@export var depletesOverTime : bool = true
@export var normalEndlagTime = 0.5
@onready var normalPopTime = popTimer.wait_time

func _ready() -> void:
	if depletesOverTime:
		$LemonDepleteTimer.start()

func _switch_weapon(newWeapon : PackedScene):
	if($AnimatedSprite2D.animation == "ReadyPop" || !doMove): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	print(spawnedWeapon.name)
	queue_free()
	




# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(_delta):
	endlagTimer.wait_time = normalEndlagTime * pow((1/1.05),GameManager.upgradeLevels[UpgradeInformation.UPGRADES.HAMMER_COOLDOWN_DECREASE])
	popTimer.wait_time = normalEndlagTime * pow((1/1.05),GameManager.upgradeLevels[UpgradeInformation.UPGRADES.HAMMER_COOLDOWN_DECREASE])
	if(GameManager.gameOver):
		GameManager.mouse_visible = true
		return
	if(doMove):
		GameManager.mouse_visible = false
		GameManager.mouse_mode = GameManager.MOUSE_MODES.SMALL
	else:
		GameManager.mouse_visible = true
		
	
	if(doMove):
		position = get_global_mouse_position()
	if(endlagTimer.time_left < 0.1 && mouseDown && !endlagTimer.is_stopped()): coyoteClick = true
	if(mouseDown && allowPop && !coyoteClick):
		
		allowPop = false
		
		popTimer.start()
		$AnimatedSprite2D.play("ReadyPop")

func _RestoreMovement():
	doMove = true
	allowPop = true
	$AnimatedSprite2D.play("Idle")
	if(removing): _switch_weapon(nextWeapon); return
	
	if(coyoteClick): 
		coyoteClick = false
		allowPop = false
		
		
		popTimer.start()
		$AnimatedSprite2D.play("ReadyPop")

func _on_lemon_deplete():
	if(GameManager.lemons != 0):
		GameManager._increase_lemons(-1)
	if(GameManager.lemons <= 0): _switch_weapon(get_default_weapon())

func _pop():
	_on_lemon_deplete()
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
	for tick in $Area2D.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop()
				$pop.play()
	endlagTimer.start()


func _on_lemon_deplete_timer_timeout() -> void:
	if not mouseDown:
		_on_lemon_deplete()
