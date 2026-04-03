extends Node2D
class_name Weapon
var combo_indicator : PackedScene = load("res://objects/combo_indicator.tscn")
@onready var mouseDown = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) 
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

static func _kill_ticks_in_area(area :Area2D, sound : AudioStreamPlayer,damage : int = 1,lemonJuiceIncrease : int = 1,lemonsIncrease : int = 0):
	for tick in area.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop(lemonJuiceIncrease,lemonsIncrease,damage)
				if tick is Node2D:
					pass
					#print("tick.globalposition" + str(tick.global_position))
				if(sound):
					sound.play()

func get_ticks_in_area(area :Area2D, sound : AudioStreamPlayer):
	var ticks : Array[Area2D]
	for tick in area.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				ticks.append(tick)
				if tick is Node2D:
					pass
					#print("tick.globalposition" + str(tick.global_position))
				if(sound):
					sound.play()
	return ticks
func _on_mouse_pressed():
	pass

func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if(event.is_pressed()):
			_on_mouse_pressed()
			mouseDown = true
		if(event.is_released()):
			mouseDown = false

func get_default_weapon() -> PackedScene:
	return WeaponInfo.weapon_data[GameManager.weapon_slots.level_one_weapons[0]].weapon_object
