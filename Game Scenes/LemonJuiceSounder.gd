extends Node

var max_lemon_juice : int = 5
var chordsToSound : int = 0
var remainderOfLemons : int = 0

@onready var streamPlayer1 : AudioStreamPlayer = $AudioStreamPlayer
@onready var streamPlayer2 : AudioStreamPlayer = $AudioStreamPlayer2
@onready var streamPlayer3 : AudioStreamPlayer = $AudioStreamPlayer3
@onready var streamPlayer4 : AudioStreamPlayer = $AudioStreamPlayer4
@onready var streamPlayer5 : AudioStreamPlayer = $AudioStreamPlayer5


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func increase_lemon_juice(currentLemonJuice : int, amountToIncrease : int) -> void:
	#play_between(currentLemonJuice, mini(currentLemonJuice + amountToIncrease,max_lemon_juice))
	play_number(mini(currentLemonJuice + amountToIncrease,max_lemon_juice))
	var totalLemonJuice = amountToIncrease + remainderOfLemons  - currentLemonJuice
	remainderOfLemons = totalLemonJuice % max_lemon_juice
	chordsToSound = floori(totalLemonJuice/max_lemon_juice)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if chordsToSound > 0:
		play_full()
		chordsToSound -= 1
	else:
		play_number(remainderOfLemons)
		remainderOfLemons = 0

## Plays the notes between `start` and `end`.
## 
## Both start and end are INCLUSIVE.
func play_between(start : int, end : int):
	if  start <= 1 and 1 <= end:
		streamPlayer1.play()
	if start <= 2 and 2 <= end:
		streamPlayer2.play()
	if start <= 3 and 3 <= end:
		streamPlayer3.play()
	if start <= 4 and 4 <= end:
		streamPlayer4.play()
	if start <= 5 and 5 <= end:
		streamPlayer5.play()

func play_number(amount_to_play : int):
	if amount_to_play >= 1:
		streamPlayer1.play()
	if amount_to_play >= 2:
		streamPlayer2.play()
	if amount_to_play >= 3:
		streamPlayer3.play()
	if amount_to_play >= 4:
		streamPlayer4.play()
	if amount_to_play >= 5:
		streamPlayer5.play()
func play_full():
	streamPlayer1.play()
	streamPlayer2.play()
	streamPlayer3.play()
	streamPlayer4.play()
	streamPlayer5.play()

func all_silent() -> bool:
	return !streamPlayer1.playing and !streamPlayer2.playing and !streamPlayer3.playing and !streamPlayer4.playing and !streamPlayer5
