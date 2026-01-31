extends Weapon
@onready var ShockTimer1 = $ShockTimer
@onready var ShockTimer2 = $ShockTimer2
@onready var ShockTimer3 = $ShockTimer3
@onready var chargeTimer = $chargeTimer
@onready var unchargeTimer = $unchargeTimer
@onready var lightning : AnimatedSprite2D = $Lightning
var lightningTargetPosition : Vector2
var charging
var removing

@export var minTimerLength = 3
@export var maxTimerLength = 8
var lemonsIncrease = 1
var level : int

@onready var GunSprite = $GunSprite
@export var AnimationNames = []

@onready var ChargeSound = $ChargeSound
@onready var electricitySound = $electricitySound
var targetPitch = 0.5
# Called when the node enters the scene tree for the first time.
func _ready():
	ShockTimer1.start(randf_range(minTimerLength,maxTimerLength))
	ShockTimer2.start(randf_range(minTimerLength,maxTimerLength))
	ShockTimer3.start(randf_range(minTimerLength,maxTimerLength))
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	charging = mouseDown
	
	targetPitch = 1 + level*0.5
	update_lighting()
	
	
	if(mouseDown):
		GunSprite.speed_scale = 1
		if(chargeTimer.is_stopped()): chargeTimer.start()
		unchargeTimer.stop()
	else: 
		GunSprite.speed_scale = 0.5
		chargeTimer.stop()
		targetPitch = 0.5
		if(unchargeTimer.is_stopped()): 
			unchargeTimer.start()
	position = get_global_mouse_position()
	
	ChargeSound.pitch_scale = move_toward(ChargeSound.pitch_scale,targetPitch,delta)
	electricitySound.volume_db = -26 + (ChargeSound.pitch_scale * 4)



func _shock():
	if(!mouseDown || GameManager.gameOver): return
	
	var theTick : Node2D
	if $Area2D.get_overlapping_areas().size() == 0:
		miss()
	for tick in $Area2D.get_overlapping_areas():
		if(!tick.get_parent().dead): 
			tick.get_parent()._onPop(0,1) # if you want it to get more lemons over time, switch the 1 to lemonsIncrease
			$shockSound.play()
			theTick = tick.get_parent()
			break
	
	if(!theTick): return
	
	lightning.position = [$leftSpoke,$midSpoke,$rightSpoke].pick_random().position
	lightningTargetPosition = theTick.global_position
	update_lighting()
	lightning.play()



func _on_shockTimer1_timeout():
	ShockTimer1.start(randf_range(minTimerLength,maxTimerLength)/(level+1))
	_shock()


func _on_shockTimer2_timeout():
	ShockTimer2.start(randf_range(minTimerLength,maxTimerLength)/(level+1))
	_shock()


func _on_shockTimer3_timeout():
	ShockTimer3.start(randf_range(minTimerLength,maxTimerLength)/(level+1))
	_shock()

func _switch_weapon(newWeapon):
	
	var spawnedWeapon = newWeapon.instantiate()
	get_parent().add_child.call_deferred(spawnedWeapon)
	removing = true
	queue_free()
	


func _charge_levelup():
	if !(level < AnimationNames.size() - 1): 
		$overcharge_ball.play("default")
		return
	level += 1
	lemonsIncrease += 1
	GunSprite.play(AnimationNames[level])
	print(AnimationNames)


func _uncharge():
	print("uncharge")
	if (level <= 0): return
	level -= 1
	GunSprite.play(AnimationNames[level])


func _on_overcharge_ball_animation_finished() -> void:
	if $overcharge_ball.animation == "default":
		$overcharge_ball.play("loop")
		$overcharge_timer.start()
		$overcharge_ball.visible = true
		


func _on_overcharge_timer_timeout() -> void:
	
	$overcharge_particles.emitting = true
	$overcharge.play()
	level = 0
	charging = false
	GunSprite.play(AnimationNames[level])
	$overcharge_ball.stop()
	$overcharge_ball.visible = false

func update_lighting() -> void:
	lightning.look_at(lightningTargetPosition)
	lightning.scale.x = roundi((lightning.global_position - lightningTargetPosition).length() / lightning.sprite_frames.get_frame_texture(lightning.animation,lightning.frame_progress).get_width())
	

func miss():
	$Miss.play()
	$miss_sound.play()
	GameManager._increase_lemons(-1)
