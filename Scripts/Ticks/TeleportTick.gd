extends Node2D
var GameManager
var targetPosition = Vector2.ZERO
var oldPosition

var moveSpeed = 1
var growSpeed = 0.1
var speedUpSpeed = 0.2

var moveProgress = 0

var spawnRange = Vector2(100,100)

var dead = false
var maxSize = 5

#teleportExclusive Variables
var teleported = false


# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager = get_tree().current_scene.get_node("GameManager")
	targetPosition.x = round(randf_range(-100,100))
	targetPosition.y = round(randf_range(-100,100))
	oldPosition = position
	$TeleportCooldown.start(randf_range(3,5))

func _onPop():
	if(!teleported):
		dead=true
		GameManager._onTickPopped()
		$AnimatedSprite2D.modulate.a = 1
		$AnimatedSprite2D.play("die")

func _teleportOut():
	if(dead): return
	
	$AnimatedSprite2D.play("teleport")
	
	if($Area2D):
		$Area2D.set_process(false)
	
	teleported = true
	print("teleport")
	$TeleportTime.start(randf_range(3,5))

func _teleportIn():
	if(dead): return
	
	$AnimatedSprite2D.play_backwards("teleport")
	print("releport")
	
	if($Area2D):
		$Area2D.set_process(true)
	
	teleported = false
	
	$TeleportCooldown.start(randf_range(4,5))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(dead):
		if(get_node_or_null("Area2D") != null):
			$Area2D.queue_free()
		$AnimatedSprite2D.z_index = -1
		$AnimatedSprite2D.modulate.a -= delta * 0.1
		if($AnimatedSprite2D.modulate.a == 0):
			queue_free()
		return
	
	if(teleported):
		$AnimatedSprite2D.modulate.a = clampf($AnimatedSprite2D.modulate.a - 0.5*delta,0,1)
		#print($AnimatedSprite2D.modulate.a)
	else:
		$AnimatedSprite2D.modulate.a = clampf($AnimatedSprite2D.modulate.a + 0.5*delta,0,1)
	
	if(is_equal_approx(targetPosition.x,position.x) && is_equal_approx(targetPosition.y,position.y) || moveProgress >= 1):
		targetPosition.x = randf_range(-spawnRange.x,spawnRange.x)
		targetPosition.y = randf_range(-spawnRange.y,spawnRange.y)
		oldPosition = position
		moveProgress = 0
	

	
	var newPosition = position

	#newPosition.x = move_toward(position.x,targetPosition.x,moveSpeed * delta)
	#newPosition.y = move_toward(position.y, targetPosition.y,moveSpeed * delta)
	
	newPosition.x = lerpf(oldPosition.x,targetPosition.x,moveProgress)
	newPosition.y = lerpf(oldPosition.y,targetPosition.y,moveProgress)
	moveProgress += (1.0/moveSpeed) * delta
	position = newPosition
	
	#moveSpeed += delta * speedUpSpeed
	moveSpeed = 1.5 - (scale.x/70)
	
	scale += Vector2.ONE * delta * growSpeed
	rotation_degrees = rad_to_deg(position.angle_to_point(get_global_mouse_position())) + 180
	
	if(scale.x > maxSize):
		dead = true
		$AnimatedSprite2D.modulate.a = 1
		$AnimatedSprite2D.play("overeat")
		get_tree().current_scene.get_node("GameManager")._onHurtPlayer(1)
		


func _onAnimationFinished():
	if($AnimatedSprite2D.animation == "teleport" && !teleported):
		$AnimatedSprite2D.play("default")
