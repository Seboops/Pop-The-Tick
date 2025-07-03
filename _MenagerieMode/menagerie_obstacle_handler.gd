extends Node2D
class_name MenagerieObstacleHandler
@export var Regions : Array[NavigationRegion2D]
@export var Obstacles : Array[Node2D]

func _ready():
	var ID : int = 0
	for region : NavigationRegion2D in Regions:
		print("region " + str(ID) + " , " + str(region))
		var obstacle = Obstacles[ID].duplicate()
		obstacle.global_position = Obstacles[ID].global_position
		region.add_child(obstacle)
		ID += 1
