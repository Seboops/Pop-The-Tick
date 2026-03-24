extends Node2D
class_name Tick
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)
var targetPosition := Vector2.ZERO
var oldPosition : Vector2
var override_spawn_location : bool
var spawn_location_override : Vector2

@export var roundID : int = 0
var do_not_initialize_position : bool
var moveSpeed : float = 1
var speedMultiplier : float = 1 # so far only used for flamethrower.
static var moveSpeedStaticMultiplierForChallenge : float = 1
var growSpeed : float = 0.1
var speedUpSpeed : float = 0.2

var moveProgress : float = 0

var spawnRange : Vector2 = Vector2(100,80)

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
var burnTexture : Image = load("res://Sprites/Particles/ScorchMarks.png")


var growthIndicatorTime : float = 0
func _enter_tree() -> void:
	if not do_not_initialize_position:
		var spawnPosition = Vector2(randf_range(-100,100),randf_range(-100,100))
		position = spawnPosition
		oldPosition = spawnPosition

# Called when the node enters the scene tree for the first time.
func _ready():
	instantiatedFire = fireObject.instantiate()
	instantiatedFire.visible = false
	instantiatedFire.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(instantiatedFire)
	if override_spawn_location:
		position = spawn_location_override
	targetPosition.x = round(randf_range(-100,100))
	targetPosition.y = round(randf_range(-100,100))
	oldPosition = position

func _post_ready():
	pass

func _onPop(lemonJuiceIncrease = 1, lemonsIncrease = 0, damage = 1):
	health -= damage
	_checkDamage(lemonJuiceIncrease,lemonsIncrease)

func _checkDamage(lemonJuiceIncrease = 1, lemonsIncrease = 0):
	if(health <= 0):
		die(lemonJuiceIncrease,lemonsIncrease)

func die(lemonJuiceIncrease = 1, lemonsIncrease = 0):
	if instantiatedFire:
		instantiatedFire.visible = false
		instantiatedFire.queue_free()
	dead=true
	GameManager._onTickPopped(roundID,lemonJuiceIncrease,lemonsIncrease,global_position)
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
	_preprocessPostDeathCheck(delta)
	
	_move(delta)
	grow(delta)
	_postProcess(delta)


func grow(delta):
	if(DebugModeHandler.enableDebug && DebugModeHandler.ticksGrowFast):
		growSpeed += delta*5
	scale += Vector2.ONE * delta * growSpeed

	if(scale.x > maxSize):
		_overeat()

func _overeat():
	dead = true
	tick_animated_sprite.play("overeat")
	tick_animated_sprite.animation_finished.connect(stainOvereat)
	GameManager._onHurtPlayer(1)
	var splat : Node2D = overeatSplatObject.instantiate()
	var splat_directory = GameManager.splat_directory
	splat_directory.add_child(splat)
	splat.position = global_position
	splat.endScale = scale/5

func _onFlamed(chainAmount : int) -> void:
	if dead: return
	#if flaming: return
	var area = $Area2D
	#if area:
		#if area is Area2D:
			#print("disabling layer 3")
			#area.set_collision_layer_value(3,false)
	if fireChainsLeft < chainAmount:
		fireChainsLeft = chainAmount
	if flaming:
		for table_top in get_tree().get_nodes_in_group("TableTop"):
			if table_top is TableTop:
				var tex : Image = burnTexture #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
				table_top.stampImageWithoutRotation.call_deferred(tex,global_position,scale/5)
	if !flaming and instantiatedFire:
		instantiatedFire.process_mode = Node.PROCESS_MODE_INHERIT
		instantiatedFire.visible = true
	flaming = true

func _move(delta):
	
	if(is_equal_approx(targetPosition.x,position.x) && is_equal_approx(targetPosition.y,position.y) || moveProgress >= 1):
		targetPosition.x = randf_range(-spawnRange.x,spawnRange.x)
		targetPosition.y = randf_range(-spawnRange.y,spawnRange.y)
		oldPosition = position
		moveProgress = 0
	position = lerp(oldPosition,targetPosition,moveProgress)
	moveProgress += moveSpeed * delta * speedMultiplier * moveSpeedStaticMultiplierForChallenge
	
	#moveSpeed = 1.5 - (scale.x/70)
	if instantiatedFire: instantiatedFire.global_rotation = 0
	rotation = position.angle_to_point(get_global_mouse_position()) + PI

func _postProcess(delta):
	pass
	

func _preprocessPostDeathCheck(delta):
	pass

func _onFire(delta):
	speedMultiplier += delta
	health -= delta / 3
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
					if tick.get_parent() is Tick:
						if tick.get_parent().fireChainsLeft < fireChainsLeft -1:
							tick.get_parent().fireChainsLeft = fireChainsLeft - 1
					if(sound):
						sound.play()
					break

func _splat():
	if !(GameManager.inChallenge and GameManager.challengeEffect == GameManager.CHALLENGE_EFFECTS.SPLATS):
		return
	var splat : Node2D = splatObject.instantiate()
	var splat_directory = GameManager.splat_directory
	splat_directory.add_child(splat)
	splat.position = global_position
	splat.endScale = scale/5

func stain():
	for table_top in get_tree().get_nodes_in_group("TableTop"):
		if table_top is TableTop:
			var tex : Texture2D = stainTexture #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
			table_top.stampImage.call_deferred(tex.get_image(),global_position,global_rotation,scale/5)
func stainOvereat():
	for table_top in get_tree().get_nodes_in_group("TableTop"):
		if table_top is TableTop:
			var tex : Texture2D = stainTextureOvereat #tick_animated_sprite.sprite_frames.get_frame_texture(tick_animated_sprite.animation,tick_animated_sprite.frame)
			table_top.stampImage.call_deferred(tex.get_image(),global_position,global_rotation,scale/5)
