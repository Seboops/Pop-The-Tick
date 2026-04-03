extends Node2D
@onready var line : Line2D = $Line2D
@onready var lime : Sprite2D = $lime
var lime_last_position : Vector2 = Vector2.ZERO
var lime_global_position : Vector2 = Vector2.ZERO
@export var lime_velocity : Vector2 = Vector2.ZERO
@onready var rope_end : Sprite2D = $rope_end
@onready var last_global_mouse_position : Vector2 = get_global_mouse_position()
@onready var GameManager = GameManagerClass.get_game_manager(self)
var remainder_damage : float = 0
var hurt_cooldown : float = 0

const number_of_segments : int = 50
const length_of_segments : float = 1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if hurt_cooldown >= 0:
		lime.dead = true
		hurt_cooldown -= delta
	else:
		lime.dead = false
	position = Vector2.ZERO
	rope_end.global_position = get_global_mouse_position()
	for i in number_of_segments - line.points.size():
		var temp = line.points
		temp.append(Vector2.ZERO)
		line.points = temp
	for i in line.points.size():
		if i == 0:
			line.points[i] = get_global_mouse_position()
		else:
			var distance_to_last : Vector2 =  line.points[i-1] - line.points[i]
			if distance_to_last.length() >= length_of_segments:
				line.points[i] = line.points[i-1] - distance_to_last.normalized() * length_of_segments
	#lime_global_position = line.points[line.points.size()-1]
	lime_global_position += lime_velocity * delta
	var lime_mouse_displacement = (get_global_mouse_position() - lime_global_position)
	var rope_length = length_of_segments*(number_of_segments)
	var did_tension_rope : bool = false
	if lime_mouse_displacement.length() > rope_length:
		lime_velocity += (lime_mouse_displacement.normalized() * ((lime_mouse_displacement.length() - rope_length) / delta))*1 #this last multiplier can be between 1 and 2       
		lime_global_position = get_global_mouse_position() -(lime_mouse_displacement.normalized() * rope_length)
		#did_tension_rope = true
		#for i in line.points.size():
			#line.points[i] = lerp(get_global_mouse_position(),lime_global_position,i/(line.points.size()-1))
	lime_velocity *= 0.1**delta
	lime.global_position = lime_global_position
	if !did_tension_rope:
		for i in line.points.size()-1:
			var end = line.points.size() -1
			if i == 0:
				line.points[end-i] = lime.global_position
			else:
				var distance_to_last : Vector2 =  line.points[end-(i-1)] - line.points[end-i]
				if distance_to_last.length() >= length_of_segments:
					line.points[end-i] = line.points[end-(i-1)] - distance_to_last.normalized() * length_of_segments
	lime.frame = clamp(GameManager.health,0,lime.hframes-1)

func _on_lime_on_pop_signal(lemonJuiceIncrease: int, lemonsIncrease: int, damage: float) -> void:
	if hurt_cooldown < 0:
		remainder_damage += damage
		var floor_damage = floor(remainder_damage)
		remainder_damage -= floor_damage
		GameManager._onHurtPlayer(floor_damage)
		hurt_cooldown = 0.5
