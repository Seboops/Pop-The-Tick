extends Control

var time_until_next_character = 0.5
var normal_time_between_characters = 0.075
@onready var label : Label = $Label
@export_multiline var part2_text : String
var ready_to_leave : bool = false
@export var title_screen : PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.visible_characters = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	time_until_next_character -= delta
	if time_until_next_character < 0:

		label.visible_characters += 1
		if label.visible_characters > label.text.length():
			if !ready_to_leave:
				$AnimationPlayer.play("switch")
				time_until_next_character = 3
				ready_to_leave = true
			else:
				$AnimationPlayer.play("exit")
		else:
			if label.text[label.visible_characters-1] != " ":
				$text_sound.play()
			match label.text[label.visible_characters-1]:
				":",".":
					time_until_next_character = 1
				",":
					time_until_next_character = 0.3
				_:
					time_until_next_character = normal_time_between_characters

func switch_to_title():
	get_tree().change_scene_to_packed(title_screen)
	
	
