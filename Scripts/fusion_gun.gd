extends Weapon
@onready var ShockTimer1 = $ShockTimer
@onready var ShockTimer2 = $ShockTimer2
@onready var ShockTimer3 = $ShockTimer3
@onready var chargeTimer = $chargeTimer
@onready var unchargeTimer = $unchargeTimer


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
	for tick in $Area2D.get_overlapping_areas():
		if(!tick.get_parent().dead): 
			tick.get_parent()._onPop(0,lemonsIncrease)
			$shockSound.play()
			theTick = tick.get_parent()
			break
	
	if(!theTick): return
	
	var lightning : AnimatedSprite2D
	lightning = $Lightning
	
	lightning.position = [$leftSpoke,$midSpoke,$rightSpoke].pick_random().position
	lightning.look_at(theTick.global_position)
	lightning.play()
	lightning.scale.x = (lightning.global_position - theTick.global_position).length() / lightning.sprite_frames.get_frame_texture(lightning.animation,lightning.frame_progress).get_width() 
	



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
	if !(level < AnimationNames.size() - 1): return
	level += 1
	lemonsIncrease += 1
	GunSprite.play(AnimationNames[level])
	print(AnimationNames)


func _uncharge():
	print("uncharge")
	if (level <= 0): return
	level -= 1
	GunSprite.play(AnimationNames[level])
