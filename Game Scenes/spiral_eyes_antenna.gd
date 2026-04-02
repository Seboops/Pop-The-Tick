extends Node2D
var antenna_angle : float
var antenna_time : float
@export var flip_direction : bool = false
@export var offset_angle_radians : float = 0
const antenna_vertices : int = 7
@onready var antennaball : AnimatedSprite2D = $AntennaBall
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var points = []
	points.resize(antenna_vertices)
	points.fill(Vector2.ZERO)
	$Line2D.points = points


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	antenna_time += delta*10
	antenna_time = wrapf(antenna_time,-PI,PI)
	antenna_angle = offset_angle_radians + -PI/2 + (cos(antenna_time)*0.3*(-1 if flip_direction else 1))
	$AntennaBall.position = Vector2.from_angle(antenna_angle)*64
	for i in $Line2D.points.size():
		$Line2D.points[i] = Vector2(lerpf(0,antennaball.position.x,(float(i)/antenna_vertices)**2),lerpf(0,antennaball.position.y,float(i)/antenna_vertices))
		if i == antenna_vertices-1:
			$AntennaBall.rotation = ($Line2D.points[i] - antennaball.position).angle() + PI/2
