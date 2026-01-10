extends TextureButton
@export var splatTex : AnimatedTexture

func _splat():
	GameManagerClass.load_on_start = true
	texture_normal = splatTex
	texture_hover = splatTex
	splatTex.pause = false
	splatTex.current_frame = 0
	disabled = true
