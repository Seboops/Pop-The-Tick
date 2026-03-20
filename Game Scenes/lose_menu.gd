extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("come_in")
	$AnimationPlayer.animation_set_next("come_in","count")
