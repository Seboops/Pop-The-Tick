@tool
extends AudioStreamPlayer
class_name NoiseGenerator
var playback # Will hold the AudioStreamGeneratorPlayback.
var sample_hz:
	get():
		return stream.mix_rate
@export_range(0.0,30000.0,0.01) var pulse_hz : float = 440.0 # The frequency of the sound wave.
var phase = 0.0

var last_peak : float = -1
var target_peak : float = 1

@export_tool_button("Play") var play_with_noise = noise_play
@export_tool_button("Stop") var stop_noise = noise_stop

func _ready():
	if !stream is AudioStreamGenerator:
		stream = AudioStreamGenerator.new()
	sample_hz = stream.mix_rate
	playback = (stream as AudioStreamGenerator).instantiate_playback()
func _process(_delta: float) -> void:
	if stream.get_length() - get_playback_position() < 0.07 and playing:
		fill_buffer()
func fill_buffer():
	var increment = pulse_hz / sample_hz
	var frames_available = playback.get_frames_available()
	
	for i in range(frames_available):
		playback.push_frame(Vector2.ONE * move_toward(last_peak,target_peak,phase))
		playback.push_frames
		phase += increment
		if phase > 1:
			last_peak = target_peak
			target_peak = randf_range(-1,1)
		#phase = fmod(phase, 1.0)
func noise_play():
	play()
	playback = get_stream_playback()
	fill_buffer()
func noise_stop():
	stop()
