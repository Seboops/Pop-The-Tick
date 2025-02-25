extends Node2D
class_name DynamicMusic
@export var MusicLevel : int
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	$Lead.volume_db = -80
	$SynthSupport.volume_db = -80
	$SupportDrums.volume_db = -80
	$UpbeatDrums.volume_db = -80
	$HeavySynth.volume_db = -80
	$Bass.volume_db = -80
	
	
	match MusicLevel:
		1:
			$Bass.volume_db = 0
		2:
			$Bass.volume_db = 0
			$SupportDrums.volume_db = 0
		3:
			$Bass.volume_db = 0
			$SynthSupport.volume_db = 0
			$SupportDrums.volume_db = 0
		4:
			$Bass.volume_db = 0
			$SupportDrums.volume_db = 0
			$SynthSupport.volume_db = 0
			$Lead.volume_db = 0
		5:
			$Bass.volume_db = 0
			$SupportDrums.volume_db = 0
			$Lead.volume_db = 0
			$SynthSupport.volume_db = 0
			$UpbeatDrums.volume_db = 0
		6:
			$Bass.volume_db = 0
			$SupportDrums.volume_db = 0
			$Lead.volume_db = 0
			$SynthSupport.volume_db = 0
			$UpbeatDrums.volume_db = 0
			$HeavySynth.volume_db = 0
	
