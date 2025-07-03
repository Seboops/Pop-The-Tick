extends CharacterBody2D
class_name MenagerieTick
@export var domainRadius : float = 100
@export var walkSpeed : float
@export var rotateSpeed = 1
@export var tickScale : float
@export var enableAvoidance : bool = false
@onready var timeToStayAtPosition = $AttentionSpan
@onready var home : Vector2 = global_position
@onready var targetPosition = global_position
var content : bool = false
var lastPosition : Vector2 = Vector2.ZERO
@onready var nav_agent = $NavigationAgent2D
@onready var targetTester : ShapeCast2D = $Tester
func _process(delta: float) -> void:
	$CollisionShape2D.scale = Vector2.ONE * tickScale
	nav_agent.path_desired_distance = 6.6 * tickScale
	nav_agent.target_desired_distance = 5 * tickScale
	nav_agent.radius = 10.67 * tickScale
	$AnimatedSprite2D.scale = Vector2.ONE * 0.2 * tickScale
	nav_agent.set_navigation_layer_value(1,false)
	nav_agent.set_navigation_layer_value(2,false)
	nav_agent.set_navigation_layer_value(3,false)
	nav_agent.set_navigation_layer_value(4,false)
	nav_agent.set_navigation_layer_value(5,false)
	nav_agent.set_navigation_layer_value(ceili(tickScale),true)

func _physics_process(delta: float) -> void:
	#print("FinalPosition: " + str(nav_agent.get_final_position())+", Position: " + str(position))
	if !content:
		targetTester.process_mode = Node.PROCESS_MODE_DISABLED
		rotation = rotate_toward(global_rotation,(nav_agent.get_next_path_position() - global_position).angle(),delta * rotateSpeed)
		#position += ((nav_agent.get_next_path_position() - global_position).normalized() * delta * walkSpeed)
		var axis = (nav_agent.get_next_path_position() - global_position).normalized() 
		if enableAvoidance:
			nav_agent.set_velocity(axis * walkSpeed)
		else:
			velocity = axis*walkSpeed
			move_and_slide()
	else:
		targetTester.process_mode = Node.PROCESS_MODE_INHERIT
	if nav_agent.is_navigation_finished() and !content:
		timeToStayAtPosition.start()
		content = true
		$AnimatedSprite2D.play("idle")
	lastPosition = position
	$debugIndicator.global_position = nav_agent.target_position
	targetTester.global_position = nav_agent.target_position

func _on_attention_span_timeout() -> void:
	nav_agent.target_position = home + Vector2.from_angle(randf_range(0,2*PI)) * domainRadius
	targetTester.global_position = nav_agent.target_position
	targetTester.force_update_transform()
	targetTester.force_shapecast_update()
	var tests = 0
	while targetTester.get_collision_count() > 0 and tests < 15:
		nav_agent.target_position = home + Vector2.from_angle(randf_range(0,2*PI)) * domainRadius
		targetTester.global_position = nav_agent.target_position
		targetTester.force_update_transform()
		targetTester.force_shapecast_update()
		tests += 1
	if tests > 15:
		print("Tested too many times")
		nav_agent.target_position = global_position
	content = false
	$AnimatedSprite2D.play("walk")
	$AbortTimer.start()


func _on_abort_timer_timeout() -> void:
	nav_agent.target_position = global_position


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()
