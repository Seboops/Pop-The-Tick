extends Weapon
var doMove = true
var allowPop = true
var removing = false
var nextWeapon : PackedScene
var bouncing = false
var bounceLevel = 0
var SpriteVelocity = 0
var SpriteOffset = 0
const gravity = 980
var didPopTicks = false
@onready var OriginalSpritePosition = $HammerSprite.position

@export var shockwaveParticles : PackedScene
@export var shockwaveColliderShape : CollisionShape2D
const minimumVelocityForShockwave : float = 500
const shockwaveSizeMultiplierToVelocity : float = 0.05
var highSpeedReached : bool = false
var lastSmashVelocity : float = 2
var lastSpriteOffset : float = 0
var timeSinceLastSmash : float = 0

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
	timeSinceLastSmash += delta
	didPopTicks = false
	if(GameManager.lemonJuice > 0 && $LemonDepleteTimer.is_stopped()): $LemonDepleteTimer.start()
	
	if(GameManager.gameOver):
		#Input.set_custom_mouse_cursor(BigCursor)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if(doMove):
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if(bouncing):
		lastSpriteOffset = SpriteOffset
		
		SpriteOffset = 0 + lastSmashVelocity*timeSinceLastSmash + 0.5*(-gravity)*pow(timeSinceLastSmash,2)
		#SpriteOffset -= SpriteVelocity * delta
		SpriteVelocity =  lastSmashVelocity + (-gravity)*timeSinceLastSmash
		
		print("Sprite Velocity :" + str(SpriteVelocity))
		print("highSpeedReached? : " + str(highSpeedReached))
		
		if abs(SpriteVelocity) > minimumVelocityForShockwave:
			highSpeedReached = true
		
		$Shadow.modulate.a = clampf((0.1+(abs(SpriteVelocity) / lastSmashVelocity)*0.8),0.1,0.8)
		$Ring.modulate.a = clampf((0.1+(lastSmashVelocity / abs(SpriteVelocity))*0.8) - (global_position - get_global_mouse_position()).length()/50,0.1,0.8)
		
		$HammerSprite.speed_scale = abs(SpriteVelocity) / 80
		if highSpeedReached:
			$LemonDepleteTimer.wait_time = 1
			if !$HammerSprite.animation == "spin":
				$HammerSprite.play("spin")
		else:
			$LemonDepleteTimer.wait_time = 2
			if(SpriteVelocity <= 0):
				print("just Pop")
				$HammerSprite.play("Pop")
			else:
				print("Ready Pop")
				$HammerSprite.play("ReadyPop")
	if(SpriteOffset < 0):
		timeSinceLastSmash = 0
		print("Collided with table. SpriteVelocity: " + str(SpriteVelocity))
		lastSmashVelocity *= 1.1
		_pop()
		
		#SpriteVelocity *= -1.1
		bounceLevel += 1 
		SpriteOffset = 0
		
		
		if(!mouseDown || removing): #(removing && !didPopTicks)):
			bouncing = false
			highSpeedReached = false
			#_switch_weapon(nextWeapon) #uncomment if you want to make it come back as soon as lemons are out
			$EndlagTime.start()
			SpriteVelocity = 0
			SpriteOffset = 0
			lastSmashVelocity = 2
			doMove = false
			allowPop = false
		
	
	$Shadow.visible = bouncing
	$Ring.visible = bouncing
	
	if(doMove):
		if bouncing:
			position += get_local_mouse_position().normalized() * minf(get_local_mouse_position().length(),(abs(SpriteVelocity/400)))
			$Ring.global_position = get_global_mouse_position()
			$Ring.visible = true
		else:
			position = get_global_mouse_position()
	$HammerSprite.position = OriginalSpritePosition + (Vector2.UP * SpriteOffset)
	if(mouseDown && allowPop):
		if !bouncing:
			bounceLevel = 0
			timeSinceLastSmash = 0
		bouncing = true
func _pop():
	$HammerSprite.play("Pop")
	
	$miss.play()
	_kill_ticks_in_area($Area2D,$pop,2)
	var shockwaveRadius = max(0, lastSmashVelocity * shockwaveSizeMultiplierToVelocity)
	shockwaveColliderShape.shape.radius = shockwaveRadius
	if lastSmashVelocity > minimumVelocityForShockwave:
		$Smash.play()
		_SpawnParticles(shockwaveRadius)
		_kill_ticks_in_area($ShockwaveArea,$pop)
		for tick in $ShockwaveArea.get_overlapping_areas():
			if(tick != null):
				if(tick.get_parent().dead == false):
					tick.get_parent()._onPop()
					didPopTicks = true
					$pop.play()

func _SpawnParticles(size_px):
	var shockwave : CPUParticles2D = shockwaveParticles.instantiate()
	get_tree().current_scene.add_child.call_deferred(shockwave)
	shockwave.global_position = $ParticleSpawnArea.global_position
	shockwave.initial_velocity_min = size_px
	shockwave.initial_velocity_max = size_px
	shockwave.emitting = true
	shockwave.get_child(0).emission_sphere_radius = size_px
	shockwave.get_child(0).emitting = true

func _RestoreMovement():
	doMove = true
	allowPop = true
	$HammerSprite.play("Idle")
	if(removing): _switch_weapon(nextWeapon); return

func _on_lemon_deplete():
	if !bouncing: return
	if(GameManager.lemons == 0): _switch_weapon(GameManager.popper)
	else: GameManager._increase_lemons(-1)
