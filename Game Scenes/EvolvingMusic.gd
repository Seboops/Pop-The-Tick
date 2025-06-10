extends AudioStreamPlayer
@export var interactiveStream : AudioStreamInteractive = stream
func resolve():
	pass

func SetLevel(level : int):
	var syncStream = interactiveStream.get_clip_stream(0)
	for i in stream.stream_count:
		if i <= level:
			stream.set_sync_stream_volume(i,0)
		else:
			stream.set_sync_stream_volume(i,-60)
