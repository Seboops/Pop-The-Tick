extends Node2D
@onready var label = $Label
@export var warningTime : int = 5
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = str(GameManager.lemons)
	if GameManager.lemons < warningTime:
		label.modulate = Color.RED
	else: 
		label.modulate = Color.WHITE
