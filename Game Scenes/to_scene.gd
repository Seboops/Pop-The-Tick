extends Node
@export var scenePath : String

func switch_to_scene():
	get_tree().change_scene_to_file(scenePath)
