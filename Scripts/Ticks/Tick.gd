extends Node2D
class_name Tick
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
var targetPosition = Vector2.ZERO
var oldPosition

@export var roundID : int = 0
var do_not_initialize_position : bool
var moveSpeed : float = 1
var speedMultiplier : float = 1 # so far only used for flamethrower.
static var growSpeedStaticMultiplierForChallenge : float = 1
var growSpeed : float = 0.1
var speedUpSpeed : float = 0.2

var moveProgress : float = 0

var spawnRange : Vector2 = Vector2(100,100)

var dead : bool = false
var flaming := false
var instantiatedFire : Node2D
var fireLemonJuiceIncrease : int = 0
var fireLemonsIncrease : int = 0
var fireChainsLeft : int = 0

@onready var tick_animated_sprite : AnimatedSprite2D = $AnimatedSprite2D

var maxSize : float = 5
@export var health : float = 1

var fireObject : PackedScene = load("res://Ticks/tick_fire.tscn")
var splatObject : PackedScene = load("res://Ticks/Splats/DefaultSplat.tscn")
var overeatSplatObject : PackedScene = load("res://Ticks/Splats/OvereatSplat.tscn")
var stainTexture : Texture2D = load("res://Sprites/Ticks/Stain1.png")
var stainTextureOvereat : Texture2D = load("res://Sprites/Ticks/Stain2.png")
var burnTexture : Texture2D = load("res://Sprites/Particles/ScorchMarks.png")


var growthIndicatorTime : float = 0
func _enter_tree() -> void:
	if not do_not_initialize_position:
		var spawnPosition = Vector2(randf_range(-100,100),randf_range(-100,100))
		position = spawnPosition
		oldPosition = spawnPosition

# Called when the node enters the scene tree for the first time.
func _ready():
	targetPosition.x = round(randf_range(-100,100))
	targetPosition.y = round(randf_range(-100,100))
	oldPosition = position

func _post_ready():
	pass

func _onPop(lemonPowerIncrease = 1, lemonsIncrease = 0):
	health -= 1
	_checkDamage(lemonPowerIncrease,lemonsIncrease)

func _checkDamage(lemonPowerIncrease = 1, lemonsIncrease = 0):
	if(health <= 0):
		die(lemonPowerIncrease,lemonsIncrease)

func die(lemonJuiceIncrease = 1, lemonsIncrease = 0):
	if instantiatedFire:
		instantiatedFire.queue_free()
	dead=true
	GameManager._onTickPopped(roundID,lemonJuiceIncrease,lemonsIncrease)
	tick_animated_sprite.play("die")
	tick_animated_sprite.animation_finished.connect(stain)
	if randf_range(scale.x,7) > 6.5:
		_splat()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(dead):
		if(get_node_or_null("Area2D") != null):
			$Area2D.queue_free()
		tick_animated_sprite.z_index = -1
		tick_animated_sprite.modulate.r = 1
		tick_animated_sprite.modulate.g = 1
		tick_animated_sprite.modulate.b = 1
		
		tick_animated_sprite.modulate.a -= delta * 0.1
		if(tick_animated_sprite.modulate.a <= 0):
			queue_free()
		return
	if flaming:
		_onFire(delta)
	_animate_challenge_growth(delta)
	_preprocessPostDeathCheck(delta)
	
	#newPosition.x = move_toward(position.x,targetPosition.x,moveSpeed * delta)
	#newPosition.y = move_toward(position.y, targetPosition.y,moveSpeed * delta)
	_move(delta)
	grow(delta)
	_postProcess(delta)


func grow(delta):
	if(DebugModeHandler.enableDebug && DebugModeHandler.ticksGrowFast):
		growSpeed += delta*5
	scale += Vector2.ONE * delta * growSpeed * growSpeedStaticMultiplierForChallenge

	if(scale.x > maxSize):
		_overeat()

func _overeat():
	dead = true
	tick_animated_sprite.play("overeat")
	tick_animated_sprite.animation_finished.connect(stainOvereat)
	get_tree().current_scene.get_node("GameManager")._onHurtPlayer(1)
	var splat : Node2D = overeatSplatObject.instantiate()
	var splatDir = GameManager.splatDir
	splatDir.add_child(splat)
	splat.position = global_position
	splat.endScale = scale/5

func _onFlamed(chainAmount : int) -> void:
	if dead: return
	if fireChainsLeft < chainAmount:
		fireChainsLeft = chainAmount
	if !flaming:
		#for table_top in get_tree().get_nodes_in_group("TableTop"):
			#if table_top is TableTop:
				#var tex : Texture2D = burnTexture #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
				#table_top.stampImage(tex.get_image(),global_position,global_rotation,scale/5)
		instantiatedFire = fireObject.instantiate()
		add_child(instantiatedFire)
	flaming = true

func _move(delta):
	
	if(is_equal_approx(targetPosition.x,position.x) && is_equal_approx(targetPosition.y,position.y) || moveProgress >= 1):
		targetPosition.x = randf_range(-spawnRange.x,spawnRange.x)
		targetPosition.y = randf_range(-spawnRange.y,spawnRange.y)
		oldPosition = position
		moveProgress = 0
	
	
	var newPosition = position
	newPosition.x = lerpf(oldPosition.x,targetPosition.x,moveProgress)
	newPosition.y = lerpf(oldPosition.y,targetPosition.y,moveProgress)
	moveProgress += ((1.0/moveSpeed) * delta) * speedMultiplier
	position = newPosition
	
	#moveSpeed += delta * speedUpSpeed
	moveSpeed = 1.5 - (scale.x/70)
	if instantiatedFire: instantiatedFire.global_rotation = 0
	rotation_degrees = rad_to_deg(position.angle_to_point(get_global_mouse_position())) + 180

func _postProcess(delta):
	pass
	

func _preprocessPostDeathCheck(delta):
	pass

func _onFire(delta):
	speedMultiplier += delta
	health -= delta / 3
	print("fireHealth:" + str(health))
	_checkDamage(fireLemonJuiceIncrease,fireLemonsIncrease)
	var targetSuccessProbabilityPerSecond = 0.9
	if randf_range(0,1) <= (1-pow(1-targetSuccessProbabilityPerSecond,delta)): #check flamethrower script for explanation for delta
		_flame_ticks_in_area($Area2D,null)

func _flame_ticks_in_area(area :Area2D, sound : AudioStreamPlayer):
	if(fireChainsLeft <= 0): return
	for tick in area.get_overlapping_areas():
		if(tick != null):
			if tick.get_parent():
				if(tick.get_parent().dead == false):
					tick.get_parent()._onFlamed(fireChainsLeft - 1)
					if(sound):
						sound.play()

func _splat():
	var splat : Node2D = splatObject.instantiate()
	var splatDir = GameManager.splatDir
	splatDir.add_child(splat)
	splat.position = global_position
	splat.endScale = scale/5

func stain():
	for table_top in get_tree().get_nodes_in_group("TableTop"):
		if table_top is TableTop:
			var tex : Texture2D = stainTexture #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
			table_top.stampImage(tex.get_image(),global_position,global_rotation,scale/5)
func stainOvereat():
	for table_top in get_tree().get_nodes_in_group("TableTop"):
		if table_top is TableTop:
			var tex : Texture2D = stainTextureOvereat #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
			table_top.stampImage(tex.get_image(),global_position,global_rotation,scale/5)
func _animate_challenge_growth(delta : float):
	if growSpeedStaticMultiplierForChallenge > 1:
		tick_animated_sprite.modulate.r = 0.8+sin(growthIndicatorTime)*0.2
		tick_animated_sprite.modulate.g = 0.8+sin(growthIndicatorTime)*0.2
		growthIndicatorTime += delta*10
		if growthIndicatorTime >= 2*PI:
			growthIndicatorTime -= 2*PI
	else:
		tick_animated_sprite.modulate.r = 1
		tick_animated_sprite.modulate.g = 1
