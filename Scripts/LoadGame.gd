extends Node
class_name SceneLoader
@export var NewScene : PackedScene
@export var DebugScene : PackedScene
@export var allowDebug : bool = false
func _load():
	if DebugModeHandler.enableDebug and allowDebug:
		get_tree().change_scene_to_packed(DebugScene)
	else:
		get_tree().change_scene_to_packed(NewScene)
		
