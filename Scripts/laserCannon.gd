extends Weapon
var charging = false
var cooldown = false
@export var laserObject : PackedScene
var chargedPower = 0
var chargeProgress = 0
var timeToChargeToFull = 2.0
var timeCharged = 0

var reflectionPower = 50
var raycast : RayCast2D
var lemonDepleteTimer : Timer
var depletionTimeMultiplier = 2
var maxCharge = 1

var removing = false
var nextWeapon : PackedScene

@onready var spriteStartPosition = $AnimatedSprite2D.position
@onready var aimIndicator = $AimIndicator
var time = 0.0
# Called when the node enters the scene tree for the first time.
func _ready():
	raycast = $RayCast2D
	lemonDepleteTimer = $lemonDepleteTimer


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	time += delta
	if(time > 360): time -= 360
	if($laserAnimator.is_playing() && $laserAnimator.current_animation == "laser"):
		_kill_ticks_in_area($Area2D,null)
	
	$AnimatedSprite2D.speed_scale -= delta * 4
	$AnimatedSprite2D.speed_scale = clampf($AnimatedSprite2D.speed_scale,1,$AnimatedSprite2D.speed_scale)
	$chargeSound.pitch_scale = $AnimatedSprite2D.speed_scale
	$chargeSound.volume_db = $chargeSound.pitch_scale
	#$AnimatedSprite2D.position.y = spriteStartPosition.y + (sin(time * $chargeSound.pitch_scale) * $chargeSound.pitch_scale * 0.25)
	
	if(cooldown): return
	
	if(charging):
		if(timeCharged > 0.2): look_at(get_global_mouse_position())
		timeCharged += delta
		var distanceToMouse = (position - get_global_mouse_position()).length()
		lemonDepleteTimer.wait_time = clampf(1 / (distanceToMouse * 0.07),0.07,1) * depletionTimeMultiplier
		#chargedPower += 1 / lemonDepleteTimer.wait_time * delta * 0.2
		chargeProgress += delta * distanceToMouse * (1/timeToChargeToFull) * 0.01
		chargeProgress = clampf(chargeProgress,0,1)
		
		var real_max_charge = maxCharge + GameManager.upgradeLevels[UpgradeInfoClass.UPGRADES.LASER_BOUNCES]
		chargedPower = lerpf(0,chargedPower + 1,chargeProgress)
		chargedPower = clampf(chargedPower,0,real_max_charge)
		if(lemonDepleteTimer.time_left > lemonDepleteTimer.wait_time): lemonDepleteTimer.start()
		$chargeSound.pitch_scale = clampf(chargeProgress * 8,0.01,chargeProgress * 8)
		$AnimatedSprite2D.speed_scale = $chargeSound.pitch_scale
		reflectionPower = floor(chargedPower)
		aimIndicator.visible = true
		aimIndicator.global_position = get_global_mouse_position()
		aimIndicator.frame = clamp(chargedPower,0,aimIndicator.vframes * aimIndicator.hframes)
	else:
		position = get_global_mouse_position()
		aimIndicator.visible = false
	
	if(charging && lemonDepleteTimer.is_stopped()):
		lemonDepleteTimer.start()
		$chargeSound.play()
	if(mouseDown&& !charging):
		charging = true
		
	if(!mouseDown && charging && !GameManager.gameOver):
		_blast()
	
	$AnimatedSprite2D.speed_scale = clampf($AnimatedSprite2D.speed_scale,1,$AnimatedSprite2D.speed_scale)
	$chargeSound.pitch_scale = $AnimatedSprite2D.speed_scale
	$chargeSound.volume_db = $chargeSound.pitch_scale * 2
	#$AnimatedSprite2D.position.y = spriteStartPosition.y + (sin(time * $chargeSound.pitch_scale) * $chargeSound.pitch_scale * 0.25)


func _blast():
	timeCharged = 0
	#$chargeSound.stop()
	chargeProgress = 0
	$blastSound.play()
	lemonDepleteTimer.stop()
	chargedPower = 0
	cooldown = true
	charging = false
	
	_kill_ticks_in_area($Area2D,null)
	
	raycast.force_raycast_update()
	
	$laserAnimator.play("Laser")
	$laser.size.x = ($RayCast2D.get_collision_point() - $laser.global_position).length()
	$StartContact.play("default")
	
	$cooldownTimer.start(clampf(reflectionPower,0.5,1))
	if(reflectionPower == 0): $EndContact.global_position = raycast.get_collision_point(); $EndContact.play("default")
	if(raycast.is_colliding() && reflectionPower != 0):
		var newLaser = laserObject.instantiate()
		newLaser.reflectionsLeft = reflectionPower
		get_tree().current_scene.add_child.call_deferred(newLaser)
		newLaser.position = raycast.get_collision_point()
		
		
		
		var targetRotation = Vector2.from_angle(rotation).bounce(raycast.get_collision_normal()).angle()
		newLaser.rotation = targetRotation
		
	for n in clampi(reflectionPower,1,3):
		_on_lemon_deplete(true)
		

func _restore_movement():
	cooldown = false


func _on_lemon_deplete(forceDeplete = false):
	if(GameManager.lemons <= 0): 
		_switch_weapon()
		return
	if(reflectionPower != maxCharge || forceDeplete): GameManager._increase_lemons(-1)
	

func _switch_weapon(newWeapon = get_default_weapon()):
	if($laserAnimator.is_playing() || charging): 
		nextWeapon = newWeapon
		if(charging && !removing): _blast()
		removing = true
		return
	
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	queue_free()


func _on_laser_animator_animation_finished(anim_name):
	if(removing): _switch_weapon(nextWeapon)
