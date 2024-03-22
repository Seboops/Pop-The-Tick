extends Node
var ticksPopped = 0


@export var normalTick : PackedScene
var normalTickSpawnRate = 1

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if(ticksPopped > 15):
		normalTickSpawnRate = 2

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
