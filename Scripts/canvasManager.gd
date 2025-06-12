extends Control
var children : Array[Node] = []
var childScales : Array = []
var childPositions : Array = []

func _ready() -> void:
	children = get_children()
	var index = 0
	childScales.resize(children.size())
	childPositions.resize(children.size())
	for i in children:
		childScales[index] = i.scale
		childPositions[index] = i.position
		index += 1
		print(i.name)
	
	

func _process(delta: float) -> void:
	var index = 0
	for i in childScales:
		children[index].scale = i / 4
		children[index].position = childPositions[index] * 0.25
		index += 1
	
