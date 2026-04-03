extends Node2D

var crawl : bool = true
var when_crawling_follow_mouse : bool = true
var target_object : Node2D
@export var left_eye : SpiralEyesEyeball
@export var right_eye : SpiralEyesEyeball
@onready var face : AnimatedSprite2D = $face
var max_total_health : float
var total_health : float
var charging_charge : bool = true
var charge_time : float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_total_health = left_eye.max_health + right_eye.max_health


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	total_health = left_eye.health + right_eye.health
	
	if !target_object:
		var possible_targets = get_tree().get_nodes_in_group("Boss Target")
		possible_targets.filter(func (x) -> bool: return x is Node2D)
		target_object = possible_targets.pick_random()
	var target_position = target_object.global_position
	var displacement = target_position - global_position
	
	var speed = total_health/max_total_health
	
	if charging_charge:
		rotation = rotate_toward(rotation, (target_position - global_position).angle() - (PI/2), delta*4)
		if position.length() < 100:
			charge_time = 1/speed
			global_position -= displacement.normalized()*delta*50*speed
		else:
			charge_time -= delta
			if charge_time <= 0:
				if face.animation != "open":
					face.play("open")
				charge_time = 1/speed
				charging_charge = false
	else:
		position += Vector2.from_angle(rotation+(PI/2))*delta*200*speed
		charge_time -= delta
		if face.animation != "open" and !face.is_playing():
			face.play("open")
		if charge_time <= 0 or position.length() > 100:
			if position.length() > 100:
				position = position.normalized() * 100
				if face.animation == "open":
					$face.play("close")
			charging_charge = true
			charge_time = 1/speed
		if $Area2D.get_overlapping_areas().size() > 0:
			face.play("close")
			Weapon._kill_ticks_in_area($Area2D,$AudioStreamPlayer,1,0,0)
	#position += Vector2.from_angle(rotation + (PI/2))*delta*100
