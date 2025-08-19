extends Control

const OG_MoveSpeed = 5
const soundVolume = -10
const doHover = false

@onready var target_position = position
@onready var original_position : Vector2 = position
@onready var button : Button = get_children()[0]
@onready var sprite : AnimatedSprite2D = button.get_node("AnimatedSprite2D")
@onready var popSound : AudioStreamPlayer = button.get_node("AudioStreamPlayer")

@export var letterType : String
@export var hasParentScript : bool = true

var popped : bool = false
var hovered : bool = false
var moveSpeed : int = 5
# Called when the node enters the scene tree for the first time.
func _ready():
	popSound.volume_db = soundVolume
	mouse_entered.connect(hover)
	mouse_exited.connect(hoverLeave)
	button.pressed.connect(_pop)

func hover():
	hovered = true

func hoverLeave():
	hovered = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if hovered && !popped && doHover:
		sprite.play("hover")
	elif(!popped):
		sprite.play("default")
	
	if is_equal_approx(position.x,target_position.x) && is_equal_approx(position.y,target_position.y):
		_set_target_position()
	elif !popped:
		var moveMultiplier = (position - target_position).normalized().abs()
		position = Vector2(move_toward(position.x,target_position.x,delta * moveSpeed * moveMultiplier.x),move_toward(position.y,target_position.y,delta * moveSpeed * moveMultiplier.y))

func _set_target_position():
	var random = randf_range(0,2)
	moveSpeed = OG_MoveSpeed
	var distance = (1/(-random-1) + 1) * 5
	
	var _rotation = randi_range(0,360)
	
	target_position = original_position + (Vector2.from_angle(_rotation) * distance)
	
func _shuffle(newPosition:Vector2):
	original_position = newPosition
	target_position = newPosition

func _pop():
	if !popped:
		get_child(0).mouse_filter = MouseFilter.MOUSE_FILTER_IGNORE
		popSound.play()
		sprite.z_index = -10
		sprite.play("pop")
		popped = true
		if hasParentScript:
			get_parent().PoppedLetters += letterType
	
