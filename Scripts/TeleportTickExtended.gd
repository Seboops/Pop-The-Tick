extends Tick

var teleported = false
# Called when the node enters the scene tree for the first time.
func _ready():
	$TeleportCooldown.start(randf_range(3,5))
func _onPop(lemonPowerIncrease = 1, lemonsIncrease = 0):
	if(!teleported): 
		$AnimatedSprite2D.modulate.a = 1
		super._onPop(lemonPowerIncrease,lemonsIncrease)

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
		super._process(delta)
		return
	
	if(teleported):
		$AnimatedSprite2D.modulate.a = clampf($AnimatedSprite2D.modulate.a - 0.5*delta,0,1)
		print($AnimatedSprite2D.modulate.a)
	else:
		$AnimatedSprite2D.modulate.a = clampf($AnimatedSprite2D.modulate.a + 0.5*delta,0,1)
		
	super._process(delta)

func _onAnimationFinished():
	if($AnimatedSprite2D.animation == "teleport" && !teleported):
		$AnimatedSprite2D.play("default")
