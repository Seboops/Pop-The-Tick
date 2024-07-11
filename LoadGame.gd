extends Node
@export var NewScene : PackedScene

func _load():
	get_tree().change_scene_to_packed(NewScene)
