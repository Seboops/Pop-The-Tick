extends AudioStreamPlayer
@export var amount : int
var amountDone : int
@export var permanent : bool
@export var pitchIncrease : float

signal onPlayed

func _ready() -> void:
	if permanent: return
	if amount > 0:
		onPlayed.emit()
		play()
	else:
		queue_free()

func _add_lemons(addAmount : int):
	if addAmount <= 0: return
	amount += addAmount
	if amount <= addAmount:
		onPlayed.emit()
		play()

func _on_finished() -> void:
	amountDone += 1
	if amountDone >= amount:
		if !permanent: queue_free()
		amount = 0
		amountDone = 0
		pitch_scale = 1
		return
	pitch_scale += pitchIncrease
	play()
	onPlayed.emit()
