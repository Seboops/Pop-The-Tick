extends Node
static var settingsConfigFile : ConfigFile = ConfigFile.new()
const configPath : String = "user://settings.cfg"

#Video
var fullscreen : bool
var integerScaling : bool
#Audio
var musicVolume : float = 1 # ranges from 0 to 1
var sfxVolume : float = 1
#controls
var weaponSelectionRightLeft : bool = true
var quickWeaponSelection : bool = false
# Called when the node enters the scene tree for the first time.
func _ready():
	load_settings()
func load_settings() -> void:
	settingsConfigFile.load(configPath)
	fullscreen = settingsConfigFile.get_value("Video","Fullscreen",false)
	integerScaling = settingsConfigFile.get_value("Video","Integer Scaling", false)
	musicVolume = settingsConfigFile.get_value("Audio","Music Volume",1)
	sfxVolume = settingsConfigFile.get_value("Audio","SFX Volume",1)
	weaponSelectionRightLeft = settingsConfigFile.get_value("Controls","weaponSelectionRightLeft", true)
	quickWeaponSelection = settingsConfigFile.get_value("Controls","quickWeaponSelection",false)
	doSettingsStuff()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func doSettingsStuff():
	if settingsConfigFile.get_value("Video","Integer Scaling", false):
		get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	else:
		get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	FullscreenHandler.set_fullscreen(settingsConfigFile.get_value("Video","Fullscreen",false))

func _process(_delta: float) -> void:
	var musicNodes = get_tree().get_nodes_in_group("Music Audio Stream Players")
	var setMusicVolume = settingsConfigFile.get_value("Audio","Music Volume")
	for node : Node in musicNodes:
		if node is AudioStreamPlayer:
			
			node.volume_db = linear_to_db(setMusicVolume) + node.get_meta("ExtraVolume",0)
	var sfxNodes = get_tree().get_nodes_in_group("SFX Audio Stream Players")
	var setSfxVolume = settingsConfigFile.get_value("Audio","SFX Volume",1)
	for node : Node in sfxNodes:
		if node is AudioStreamPlayer:
			
			node.volume_db = linear_to_db(setSfxVolume) + node.get_meta("ExtraVolume",0)

func save_changes():
	settingsConfigFile.set_value("Video","Fullscreen",fullscreen)
	settingsConfigFile.set_value("Video","Integer Scaling",integerScaling)
	settingsConfigFile.set_value("Audio","Music Volume",musicVolume)
	settingsConfigFile.set_value("Audio","SFX Volume",sfxVolume)
	settingsConfigFile.set_value("Controls","weaponSelectionRightLeft",weaponSelectionRightLeft)
	settingsConfigFile.set_value("Controls","quickWeaponSelection",quickWeaponSelection)
	settingsConfigFile.save(configPath)
	doSettingsStuff()
