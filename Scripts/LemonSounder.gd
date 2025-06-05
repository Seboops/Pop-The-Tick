extends AudioStreamPlayer
@export var amount : int
var amountDone : int
@export var pitchIncrease : float
func _ready() -> void:
	if amount > 0:
		play()
	else:
		queue_free()

func _on_finished() -> void:
	amountDone += 1
	if amountDone >= amount:
		queue_free()
		return
	pitch_scale += pitchIncrease
	play()
