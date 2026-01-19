@tool
@icon("res://Icons/SfxDuplicator.png")
extends Node
class_name SFX_Spawner
@export_range(0.01, 4, 0.01) var max_pitch : float = 1:
	set(input):
		max_pitch = input
		if input < min_pitch:
			min_pitch = input
@export_range(0.01, 4, 0.01) var min_pitch : float = 1:
	set(input):
		min_pitch = input
		if input > max_pitch:
			max_pitch = input
@export var audio : AudioStream

func on_sfx_finished(streamPlayer : AudioStreamPlayer):
	streamPlayer.queue_free()

func random_pitch_play_node_settings():
	var SFX = AudioStreamPlayer.new()
	add_child.call_deferred(SFX)
	SFX.finished.connect(SFX.queue_free)
	SFX.stream = audio
	SFX.pitch_scale = randf_range(min_pitch,max_pitch)
	SFX.autoplay = true
	SFX.bus = AudioServer.get_bus_name(SettingsManager.SFX_AUDIO_INDEX)

func random_pitch_play(inputAudio : AudioStream, minPitch : float = 1, maxPitch : float = 1):
	if minPitch > maxPitch:
		push_warning("Min is greater than max, flipping")
		var oldmax = max
		maxPitch = minPitch
		minPitch = oldmax
	var SFX = AudioStreamPlayer.new()
	add_child.call_deferred(SFX)
	SFX.finished.connect(SFX.queue_free)
	SFX.stream = inputAudio
	SFX.pitch_scale = randf_range(minPitch,maxPitch)
	SFX.autoplay = true
	SFX.add_to_group("SFX Audio Stream Players")
