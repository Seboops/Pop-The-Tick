extends Node2D
class_name ObjectManager
@export var selectedObject : PackedScene
@export var objectDirectory : Node2D
@export var tickDirectory : Node2D
@export var isObstacle : bool = true
@export var navigationRegions : Array[NavigationRegion2D]
@export var cameraObject : Camera2D
@export_enum("ObjectPlacement","GrowTicks","MoveCamera") var mode : int
enum MODES {OBJECT_PLACEMENT,GROW_TICKS,MOVE_CAMERA,OBJECT_MOVE}
var mouseDown = false
var mouseJustDown = false
var lastMousePositionLocal : Vector2
var mousePositionLocal : Vector2
@onready var growArea : Area2D = $Area2D

func _process(delta: float) -> void:
	if mouseDown:
		match mode:
			MODES.GROW_TICKS:
				growTicks()
			MODES.OBJECT_MOVE:
				moveObjects()

	mouseJustDown = false
func _physics_process(delta: float) -> void:
	mousePositionLocal = get_global_mouse_position()
	if mouseDown:
		match mode:
			MODES.MOVE_CAMERA:
				moveCamera()
	lastMousePositionLocal = get_global_mouse_position()
func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if event.is_pressed():
			lastMousePositionLocal = get_local_mouse_position()
			mousePositionLocal = get_local_mouse_position()
			mouseDown = true
			mouseJustDown = true
			if mode == MODES.OBJECT_PLACEMENT:
				spawnObjects()
		if event.is_released():
			mouseDown = false

func setPlace():
	mode = MODES.OBJECT_PLACEMENT
func setGrow():
	mode = MODES.GROW_TICKS
func setCamera() -> void:
	mode = MODES.MOVE_CAMERA
func setMode(modeSet : int):
	mode
func setMove():
	mode = MODES.OBJECT_MOVE
func spawnObjects():
	if selectedObject == null: return
	if isObstacle:
		print("Spawning Object")
		var obj : MenagerieObject = selectedObject.instantiate()
		objectDirectory.add_child.call_deferred(obj)
		obj.global_position = get_global_mouse_position()
	else:
		print("Spawning Tick")
		var tick : MenagerieTick = selectedObject.instantiate()
		tickDirectory.add_child.call_deferred(tick)
		tick.global_position = get_global_mouse_position()

func growTicks():
	growArea.global_position = get_global_mouse_position()
	growArea.force_update_transform()
	for obj in growArea.get_overlapping_bodies():
		if obj is MenagerieTick:
			var tick : MenagerieTick = obj
			tick.tickScale += get_process_delta_time()
			tick.tickScale = clamp(tick.tickScale,1,5)
func moveCamera():
	cameraObject.position += lastMousePositionLocal - mousePositionLocal
func moveObjects():
	var smallestDistance : float = INF
	var selectedChild : Node2D = null
	for child : Node2D in objectDirectory.get_children():
		var distance = (child.global_position - get_global_mouse_position()).length()
		if distance < smallestDistance:
			smallestDistance = distance
			selectedChild = child
	if selectedChild != null:
		selectedChild.global_position = get_global_mouse_position()
