extends Node

#@onready var borderless = ProjectSettings.get("display/window/size/borderless")

# Called when the node enters the scene tree for the first time.
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
#	if get_window().content_scale_stretch == Window.CONTENT_SCALE_STRETCH_INTEGER:
#		get_window().content_scale_factor = min(max(1,floori(get_window().size.y / (648/3) )),max(1,floori(get_window().size.x / (1152/3) )))
#		print(get_window().size.y / (648/3))
	if(Input.is_action_just_pressed("Fullscreen")):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,false)
			SettingsManager.fullscreen = false
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
			SettingsManager.fullscreen = true
			
func set_fullscreen(state : bool):
	if !state:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,false)
		SettingsManager.fullscreen = false
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
		SettingsManager.fullscreen = true

func get_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
