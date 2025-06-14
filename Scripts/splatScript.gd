extends Node2D
@export var sprites : Array[Texture2D]
@export var spread : float
@export var splats : int
@export var scaleSpeed := 5.0
@export var endScale := Vector2.ONE

var time := 0.0
@export var fadeTime := 10.0
var fadeTimeElapsed := 0.0
@onready var fadeSpeed = 1/fadeTime

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scale = Vector2.ZERO
	for i in splats:
		var splatsprite : Sprite2D = Sprite2D.new()
		splatsprite.texture = sprites.pick_random()
		splatsprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(splatsprite)
		splatsprite.global_position = global_position + Vector2(randf_range(-spread,spread),randf_range(-spread,spread))
		splatsprite.rotation_degrees = randf_range(0,360)
		splatsprite.z_as_relative = true
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta * scaleSpeed
	time = clamp(time,0,1)
	scale = Vector2.ONE * clampf(time,0,1) * endScale
	
	fadeTimeElapsed += delta * fadeSpeed
	modulate.a = 1 - fadeTimeElapsed
	position += Vector2.DOWN * delta * fadeSpeed
	
