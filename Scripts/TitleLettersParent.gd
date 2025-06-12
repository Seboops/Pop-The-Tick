extends Control

var positions = []
var Zindeces = []
var children
var numbers = []
var tempNumbers = []
var rearrangeSpeed = 50

var PoppedLetters = ""
@export var DebugAudioStream : AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready():
	children = get_children()
	numbers.resize(children.size())
	positions.resize(children.size())
	Zindeces.resize(children.size())
	for i in children.size():
		numbers[i] = i
		positions[i] = children[i].position
		Zindeces[i] = children[i].get_children()[0].z_index


func _shuffle():
	tempNumbers = numbers.duplicate()
	var positionID = 0
	for i in children.size():
		positionID = tempNumbers.pick_random()
		tempNumbers.erase(positionID)
		children[i].moveSpeed = rearrangeSpeed
		children[i]._shuffle(positions[positionID])
		if children[i].popped != true:
			children[i].get_children()[0].z_index = Zindeces[positionID]
	
	print(PoppedLetters)
	if PoppedLetters == "toetip":
		print("Debug Mode Enabled!")
		DebugModeHandler.enableDebug = true
		DebugAudioStream.play()
