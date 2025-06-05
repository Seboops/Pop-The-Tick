extends Weapon
var doMove = true
var allowPop = true
var removing = false
var nextWeapon : PackedScene
var bouncing = false
var bounceLevel = 0
var SpriteVelocity = 0
var SpriteOffset = 0

var didPopTicks = false
@onready var OriginalSpritePosition = $HammerSprite.position

func _switch_weapon(newWeapon = GameManager.popper):
	if(bouncing || !allowPop): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	queue_free()
	

# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager = get_tree().current_scene.get_node("GameManager")


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta):
	didPopTicks = false
	if(GameManager.lemonPower > 0 && $LemonDepleteTimer.is_stopped()): $LemonDepleteTimer.start()
		
	if(GameManager.gameOver):
		#Input.set_custom_mouse_cursor(BigCursor)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if(doMove):
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if(bouncing):
		SpriteOffset -= SpriteVelocity * delta
		SpriteVelocity += 95 * delta
		
		$Shadow.modulate.a = clampf(1 - (SpriteOffset * 0.01),0.1,1)
		
		if(SpriteVelocity > 0):
			$HammerSprite.play("Pop")
		else:
			$HammerSprite.play("ReadyPop")
	if(SpriteOffset < 0):
		SpriteVelocity *= -1.1
		bounceLevel += 1 
		SpriteOffset = 0
		
		_pop()
		_pop()
		if(!mouseDown || (removing && !didPopTicks)):
			bouncing = false
			#_switch_weapon(nextWeapon) #uncomment if you want to make it come back as soon as lemons are out
			$EndlagTime.start()
			SpriteVelocity = 0
			doMove = false
			allowPop = false
		
	
	$Shadow.visible = bouncing
	
	if(doMove):
		if bouncing:
			position += get_local_mouse_position().normalized() * minf(get_local_mouse_position().length(),(bounceLevel*0.01))
		else:
			position = get_global_mouse_position()
	$HammerSprite.position = OriginalSpritePosition + (Vector2.UP * SpriteOffset)
	if(mouseDown && allowPop):
		if !bouncing:
			bounceLevel = 0
		bouncing = true
func _pop():
	$HammerSprite.play("Pop")
	
	$miss.play()
	
	for tick in $Area2D.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop()
				didPopTicks = true
				$pop.play()
			
	

func _RestoreMovement():
	doMove = true
	allowPop = true
	$HammerSprite.play("Idle")
	if(removing): _switch_weapon(nextWeapon); return

func _on_lemon_deplete():
	if(GameManager.lemons == 0): _switch_weapon(GameManager.popper)
	else: GameManager.lemons -= 1
