extends AudioStreamPlayer
class_name EvolvingMusic
@onready var interactiveStream : AudioStreamInteractive = stream
@export var syncStreamIndex : int = 0

var startingLevel = 0

func _ready():
	SetLevel(startingLevel)

func resolve():
	if get_stream_playback().get_current_clip_index() == syncStreamIndex:
		get_stream_playback().switch_to_clip_by_name("Resolution")
		$ResetMusicLevelTimer.start()

func AfterResolve():
	print("Finished")
	SetLevel(0)

func SetLevel(level : int):
	if interactiveStream == null:
		startingLevel = level
		return
	$ResetMusicLevelTimer.stop()
	var syncStream = interactiveStream.get_clip_stream(0)
	for i in syncStream.stream_count:
		if i <= level:
			syncStream.set_sync_stream_volume(i,0)
		else:
			syncStream.set_sync_stream_volume(i,-60)

func StartBattleSong():
	get_stream_playback().switch_to_clip_by_name("BattleIntro")
func EndBattleSong():
	get_stream_playback().switch_to_clip_by_name("BattleOutro")
