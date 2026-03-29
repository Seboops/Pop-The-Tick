@tool
extends Node2D
@export var target_node : Node2D
@export var global_target_position : Vector2
@export var leg_segment_length : float
@export var normal : float
@export var flip_direction : bool = false
@export var do: bool = true
@export var always_reset_to_tangent : bool = false
var target_mix_0to1 : float = 1
@onready var last_target : Vector2 = global_target_position
@onready var last_global_position : Vector2 = global_position
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var angle_difference_for_reset : float = angle_difference(wrapf(global_rotation + normal,-PI,PI) ,(global_target_position - global_position).angle())
	var possible_target_position : Vector2 = global_position + Vector2.from_angle(global_rotation + normal)*leg_segment_length*1.5
	#print((global_target_position - global_position).angle())
	if target_node:
		global_target_position = target_node.global_position
	var narrowing_factor : float = 1.8
	var too_vertical = ((global_target_position - global_position).angle() > -narrowing_factor and (global_target_position - global_position).angle() < narrowing_factor)
	if flip_direction:
		too_vertical = ((global_target_position - global_position).angle() < -(PI-narrowing_factor) or (global_target_position - global_position).angle() > PI-narrowing_factor)
	if (global_target_position - global_position).length() > 1.75*leg_segment_length or (possible_target_position - global_target_position).length() > 50 or always_reset_to_tangent:             
		var compensated_position : Vector2 = global_position + Vector2.from_angle(global_rotation + normal)*leg_segment_length + ((global_position - last_global_position).normalized()*25)
		#var uncompensated_position : Vector2 = global_position + Vector2.from_angle(global_rotation + normal)*leg_segment_length
		#if (compensated_position - global_position).length() >= (uncompensated_position - global_position).length():
			#global_target_position = compensated_position
		#else:
			#global_target_position = uncompensated_position 
		last_target = global_target_position
		target_mix_0to1 = 0
		global_target_position = compensated_position
	if !do: return
	var displayed_global_target_position : Vector2 = lerp(last_target,global_target_position, target_mix_0to1)
	var displacement : Vector2 = displayed_global_target_position - global_position
	var distance : float = displacement.length()
	var theta : float = acos(distance/(2*leg_segment_length))
	var vertex_local : Vector2 = leg_segment_length*Vector2.from_angle(displacement.angle() + theta)
	if flip_direction:
		vertex_local = leg_segment_length*Vector2.from_angle(displacement.angle() - theta)
	$Line2D.points[1] = vertex_local
	$Line2D.points[2] = displacement
	target_mix_0to1 = clamp(target_mix_0to1 + delta*10 + (last_global_position - global_position).length()/(delta*1000),0,1)
	last_global_position = global_position
