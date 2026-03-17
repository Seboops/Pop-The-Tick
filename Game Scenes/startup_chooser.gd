extends Node
@export var startups : Array[StartupData]
@export var fallback : PackedScene
func _ready() -> void:
	var valid_startups : Array[StartupData] = startups.duplicate().filter(func (startup : StartupData): 
		return SaveManager.scores.any(func (score_test: int): 
			return score_test >= startup.required_high_score))
	print(valid_startups)
	var weights : Array[float] = []
	for i in valid_startups:
		weights.append(i.weight)
	
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	print(weights)
	if weights.size() <= 0 or valid_startups.size() <= 0 or !rng:
		get_tree().change_scene_to_packed.call_deferred(fallback)
		return
	get_tree().change_scene_to_packed.call_deferred(valid_startups[rng.rand_weighted(weights)].scene)
