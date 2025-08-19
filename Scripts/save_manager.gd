extends Node
var configFile := ConfigFile.new()
var savePath := "user://popTheTickSaves.ini"
var scores : Array = [0]
# Called when the node enters the scene tree for the first time.
func _ready():
	configFile.load_encrypted_pass(savePath,"ptt_Secur1ty_OPUS")
	scores = configFile.get_value("Scores","Scores",[0])
	print(str(scores))

func _save_score(scoreID : int, score : int):
	scores[scoreID] = score
	
	configFile.set_value("Scores","Scores",scores)
	configFile.save_encrypted_pass(savePath,"ptt_Secur1ty_OPUS")

func resetScores():
	var i = 0
	while i < scores.size():
		scores[i] = 0
		i += 1
	configFile.set_value("Scores","Scores",scores)
	configFile.save_encrypted_pass(savePath,"ptt_Secur1ty_OPUS")
