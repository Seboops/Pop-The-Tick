extends AudioStreamPlayer
class_name EvolvingMusic
var interactiveStream : AudioStreamInteractive = stream
@export var syncStreamIndex : int = 0

var startingLevel = 1
var music_level = 1:
	set(value):
		if interactiveStream == null:
			startingLevel = value
			return
		$ResetMusicLevelTimer.stop()
		var syncStream = interactiveStream.get_clip_stream(0)
		for i in syncStream.stream_count:
			if i <= value-1 or (i == syncStream.stream_count - 1 and SettingsManager.moreCowbell):
				syncStream.set_sync_stream_volume(i,0)
			else:
				syncStream.set_sync_stream_volume(i,-60)
func _ready():
	interactiveStream = stream
	SetLevel(startingLevel)

func resolve():
	if GetLevel() <= 1: return
	if get_stream_playback().get_current_clip_index() == syncStreamIndex:
		get_stream_playback().switch_to_clip_by_name("Resolution")
		$ResetMusicLevelTimer.start()

func AfterResolve():
	print("Finished")
	music_level = 1

func SetLevel(level : int):
	if interactiveStream == null:
		startingLevel = level
		return
	$ResetMusicLevelTimer.stop()
	var syncStream = interactiveStream.get_clip_stream(0)
	for i in syncStream.stream_count:
		if i <= level-1 or (i == syncStream.stream_count - 1 and SettingsManager.moreCowbell):
			syncStream.set_sync_stream_volume(i,0)
		else:
			syncStream.set_sync_stream_volume(i,-60)

func GetLevel() -> int:
	var syncStream = interactiveStream.get_clip_stream(0)
	var currentLevel : int = 0
	for i in syncStream.stream_count - 1:
		if syncStream.get_sync_stream_volume(i) > -59:
			currentLevel += 1
	return currentLevel
func maxLevel() -> int:
	return interactiveStream.get_clip_stream(0).stream_count - 1 ## minus one because of more cowbelll
func StartBattleSong():
	get_stream_playback().switch_to_clip_by_name("BattleIntro")
func EndBattleSong():
	get_stream_playback().switch_to_clip_by_name("BattleOutro")


func advance_or_stay():
	if music_level + 1 > maxLevel():
		return
	music_level += 1
func advance_or_reset():
	if music_level + 1 > maxLevel():
		resolve()
		return
	music_level += 1
