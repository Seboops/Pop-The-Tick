extends Label
class_name TutorialText

var tutorial_text : String = "":
	set(value):
		tutorial_text = value
		text = tutorial_text.to_upper()
		character_progress = 0
		desired_progress = value.length()+1
		modulate.a = 1
var character_progress : float = 0
var desired_progress : int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if character_progress < desired_progress:
		character_progress = move_toward(character_progress,desired_progress,delta*30)
		if visible_characters != ceili(character_progress):
			visible_characters = ceili(character_progress)
			print("visible Characters:"  + str(visible_characters))
			$click.play()
	else:
		modulate.a = max(0,modulate.a - delta/4)
