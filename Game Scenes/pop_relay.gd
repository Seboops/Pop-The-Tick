extends Node
signal on_pop_signal(lemonJuiceIncrease : int, lemonsIncrease : int, damage : float)
const dead = false ## dummy value so it's compatible with the popping algorithm
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _onPop(lemonJuiceIncrease = 1, lemonsIncrease = 0, damage = 1):
	on_pop_signal.emit(lemonJuiceIncrease,lemonsIncrease,damage)
