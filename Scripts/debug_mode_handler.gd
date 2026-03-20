extends Node

var debugDefaultConfigFile : ConfigFile
const debugDefaultPath : String = "user://debDef.whatisthisthingandwhyisitwearingascienceteamuniform"
var autoDebug : bool = false

var starting_green_slot : WeaponInfoClass.WEAPON_TYPES = WeaponInfoClass.WEAPON_TYPES.NOTHING
var enableDebug := false
var invincible = false
var lemonsStartOutWith := 0
var ticksPoppedLevel := 0
var poppedTicks := 0

var allWeaponsEnabled := false
var infiniteLemons := false
var ticksGrowFast := false
var DisableDifficultyChanges := false
var changeSpawnTime := false
var musicLevel := 1
var TenSecondChallengeDelay := false

var AlwaysShop:= false

var ChangeTickWeights := false
var tickWeights = [1,0,0,0,0,0.1]
enum tickID {normal,teleport,armored,giant,splitter,golden}
var tickSpawnTime = 0.1

func _enter_tree() -> void:
	debugDefaultConfigFile = ConfigFile.new()
	if FileAccess.file_exists(debugDefaultPath):
		print("file Exists")
		debugDefaultConfigFile.load_encrypted_pass(debugDefaultPath,"ptt_Secur1ty_BAEST")
	var autoDebug = debugDefaultConfigFile.get_value("main","debugModeEnabled",false)
	enableDebug = debugDefaultConfigFile.get_value("main","debugModeEnabled",false)

func create_default() -> void:
	print(autoDebug)
	debugDefaultConfigFile.set_value("main","debugModeEnabled",autoDebug)
	print("creating File")
	print(debugDefaultConfigFile.save_encrypted_pass(debugDefaultPath,"ptt_Secur1ty_BAEST") == OK)
	print(FileAccess.file_exists(debugDefaultPath))
