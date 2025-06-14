extends Node
var configFile := ConfigFile.new()
var savePath := "user://popTheTickSaves.ini"
var scores = [0]
# Called when the node enters the scene tree for the first time.
func _ready():
	print("Config File: " + str(configFile.load_encrypted_pass(savePath,"ptt_Secur1ty_OPUS")))
	scores = configFile.get_value("Scores","Scores",[0])

func _save_score(scoreID : int, score : int):
	scores[scoreID] = score
	
	configFile.set_value("Scores","Scores",scores)
	configFile.save_encrypted_pass(savePath,"ptt_Secur1ty_OPUS")
