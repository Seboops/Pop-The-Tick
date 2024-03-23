extends Node
var ticksPopped = 0


@export var normalTick : PackedScene
var normalTickSpawnRate = 1

@export var HealthBar : Sprite2D
@export var LoseTitle : Sprite2D
var damage = 0
var gameOver = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if(HealthBar != null):
		HealthBar.frame = clampi(damage,0,HealthBar.hframes)

		gameOver = damage >= HealthBar.hframes
		if(LoseTitle != null):
			LoseTitle.visible = gameOver
		
	print(damage)
	if(ticksPopped > 15):
		normalTickSpawnRate = 2
		$Timer.wait_time = 1.25
	
	
	

func _spawnTick():
	print("tick")
	for i in round(randf_range(1,normalTickSpawnRate)):
		var spawnedTick = normalTick.instantiate()
		get_tree().current_scene.add_child(spawnedTick)
		
		var spawnPosition = Vector2.ZERO
		spawnPosition.x = randf_range(-spawnedTick.spawnRange.x,spawnedTick.spawnRange.x)
		spawnPosition.y = randf_range(-spawnedTick.spawnRange.y,spawnedTick.spawnRange.y)
		spawnedTick.position = spawnPosition
		spawnedTick.oldPosition = spawnPosition

func _onTickPopped():
	print("you Popped the Tick!")
	ticksPopped += 1

func _onHurtPlayer(dealDamage : int):
	damage += dealDamage
