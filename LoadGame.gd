extends Node
@export var NewScene : PackedScene
@export var DebugScene : PackedScene

func _load():
	if DebugModeHandler.enableDebug:
		get_tree().change_scene_to_packed(DebugScene)
	else:
		get_tree().change_scene_to_packed(NewScene)
