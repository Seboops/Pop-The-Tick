extends Camera3D
var time_until_change_location : float = 2
var last_position : Vector3
var last_rotation : Quaternion
var transitioning_weight : float = 0
var target : Node3D
@export var targets : Array[Node3D]
@export var curve : Curve
var current_target_id : int = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target = targets[current_target_id]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_until_change_location -= delta
	transitioning_weight = min(1, transitioning_weight + delta)
	
	var processed_weight : float = curve.sample(transitioning_weight)
	position = lerp(last_position,target.global_position, processed_weight)
	quaternion = lerp(last_rotation, target.quaternion,processed_weight)

func _unhandled_input(event: InputEvent) -> void:
	if !event.is_pressed(): return
	print("timeout")
	transitioning_weight = 0
	last_position = global_position
	last_rotation = quaternion
	time_until_change_location = 8
	current_target_id = wrapi(current_target_id + 1,0,targets.size())
	target = targets[current_target_id]
