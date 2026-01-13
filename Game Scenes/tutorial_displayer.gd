extends CanvasLayer
class_name TutorialDisplay
@export var tutorial_data : TutorialData:
	set(value):
		tutorial_data = value
		icon.texture = value.texture
		label.text = value.text.to_upper()
@export var icon : TextureRect
@export var label : Label
