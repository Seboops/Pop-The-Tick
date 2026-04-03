extends Node3D
@export var album_covers : Array[Texture2D]

var current_album : int = 0
@export var animation_player : AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func cycle_textures():
	current_album = current_album_plus(-1)
	$Cover.texture = album_covers[current_album]
	$Cover2.texture = album_covers[current_album_plus(-1)]
	$Cover3.texture = album_covers[current_album_plus(-2)]
	$Cover4.texture = album_covers[current_album_plus(1)]

func current_album_plus(adding : int) -> int:
	return wrapi(current_album + adding,0,album_covers.size())


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "next_album":
		cycle_textures()
		animation_player.play("next_album")
