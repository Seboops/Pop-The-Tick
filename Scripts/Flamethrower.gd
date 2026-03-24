extends Weapon
var allowCharge = true
var firing = false
var charging = false
var removing = false

var nextWeapon : PackedScene
var chainAmount = 5

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta):
	if(GameManager.gameOver):
		#Input.set_custom_mouse_cursor(BigCursor)
		GameManager.mouse_visible = true
		return
	position = get_global_mouse_position()
	if(mouseDown && allowCharge && !firing && !charging && GameManager.lemons >= 4):
		$ChargeTime.start()
		$Start.play()
		$StartSoundTimout.start()
		charging = true
		$Body.play("charge")
	
	if(firing):
		if(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
			_fire(delta)
		else:
			_cooldown()

func _fire(delta):
	$Body.play("fire")
	for tick in $Area2D.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				
				var targetSuccessProbabilityPerSecond = 0.9 #these two lines try to make the probability of hitting a tick in one second the same (or at least close to it) no matter what framerate you are on
				#print((1-pow(1-targetSuccessProbabilityPerSecond,delta))) #this is just for debugging it doesn't count in the "these two lines"
				if randf_range(0,1) <= (1-pow(1-targetSuccessProbabilityPerSecond,delta)): #Delta here represents 1/1/delta because it's trying to be a square root, showing how many times per second this function will happen.
					tick.get_parent()._onFlamed(chainAmount)
					if tick is Tick:
						tick.fireChainsLeft = chainAmount
					return
			

func _startFire():
	charging = false
	$Fire.play("fireUp")
	firing = true

func _cooldown():
	firing = false
	allowCharge = false
	$Body.play("cooldown")
	$Fire.play("cooldown")
	$Cooldown.start()
	$End.play()
	$Continuous.stop()

func _RestoreFirability():
	allowCharge = true
	$Body.play("idle")


func _on_fire_animation_finished():
	if($Fire.animation == "fireUp"):
		$Fire.play("fire")


func _on_start_sound_finished():
	if(charging || firing):
		$Continuous.play()
	else:
		$End.play()

func _switch_weapon(newWeapon = GameManager.popper):
	if($End.playing || firing || charging): removing = true; nextWeapon = newWeapon; return
	var spawnedWeapon = newWeapon.instantiate()
	get_parent().add_child.call_deferred(spawnedWeapon)
	removing = true
	queue_free()

func _on_lemon_deplete():
	#if(GameManager.lemons >= 0):
		#GameManager._increase_lemons(-1)
	if(charging):
		GameManager._increase_lemons(-2)
		
	if(firing):
		GameManager._increase_lemons(-3)
		
		if(!GameManager.lemons >= 4):
			print("noLemons")
			print(GameManager.lemons)
			_cooldown()
	
	GameManager.lemons = max(0,GameManager.lemons)
	if(GameManager.lemons == 0 && !$End.playing):
		_switch_weapon(get_default_weapon())


func _on_end_sound_finished():
	if(removing):
		_switch_weapon(nextWeapon)
