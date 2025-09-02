extends Node2D
var rot = 0
var targetRot = 0

var oldPosition
var dead : bool = false
var roundID : int = 0
var rotateAround = false
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
# Called when the node enters the scene tree for the first time.
func _ready():
	targetRot = randf_range(0,3 * PI)
	_spawnTick()

func _spawnTick():
	if(dead): return
	GameManager._spawnTick(position, [GameManager.massiveTick])

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(dead):
		modulate.a -= delta * 0.1
		if(modulate.a <= 0):
			queue_free()
		return
	if($LeftEye.dead && $RightEye.dead):
		dead=true
		$Body.play("die")
		GameManager._onTickPopped(roundID,2,0,global_position)

	
	if(!rotateAround):
		position = Vector2(move_toward(position.x, sin(targetRot)*1.5 * 120, delta * 200),move_toward(position.y, cos(targetRot) * 120, delta * 200))
		rotation_degrees = rad_to_deg(position.angle_to_point(Vector2.ZERO)) + 45 + 180
		if(is_equal_approx(position.x,sin(targetRot)*1.5 * 120) && is_equal_approx(position.y,cos(targetRot)*120)):
			rot = targetRot
			rotateAround = true
		return
	
	if(is_equal_approx(targetRot,rot)):
		targetRot = randf_range(0,3 * PI)
	rot = move_toward(rot,targetRot,delta * 0.5)
	position = Vector2(sin(rot)*1.5,cos(rot)) * 120
	rotation_degrees = rad_to_deg(position.angle_to_point(Vector2.ZERO)) + 45 + 180
	
