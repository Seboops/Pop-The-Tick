extends Node2D
class_name DynamicMusic
@export var MusicLevel : int
@onready var internalMusicLevel = MusicLevel
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
var wantToResolve := false
var changeFrequency = 4
var lastSoundPoint = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _resolve():
	wantToResolve = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	if(fmod($Lead.get_playback_position(),changeFrequency) > fmod(lastSoundPoint, changeFrequency)):
		internalMusicLevel = MusicLevel
		if(wantToResolve): 
			$Resolution.play()
			wantToResolve = false
	$Lead.volume_db = -80
	$SynthSupport.volume_db = -80
	$SupportDrums.volume_db = -80
	$UpbeatDrums.volume_db = -80
	$HeavySynth.volume_db = -80
	$Bass.volume_db = -80
	
	if $Resolution.playing: return
	#$Resolution.volume_db = lerp(0,-80,$Resolution.get_playback_position() + AudioServer.get_time_since_last_mix() / $Resolution.stream._get_length())
	match internalMusicLevel:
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
	
	lastSoundPoint = $Lead.get_playback_position()


func _on_resolution_finished() -> void:
	$Bass.play()
	$SupportDrums.play()
	$Lead.play()
	$SynthSupport.play()
	$UpbeatDrums.play()
	$HeavySynth.play()


func _on_lead_finished() -> void:
	$Bass.play()
	$SupportDrums.play()
	$Lead.play()
	$SynthSupport.play()
	$UpbeatDrums.play()
	$HeavySynth.play()
