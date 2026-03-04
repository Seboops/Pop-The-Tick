extends Resource
class_name RoundData
@export var ticks_to_pop_until_next_round : int = 1

@export_group("Tick Weights")
@export var tick_weight_modifiers : Dictionary[GameManagerClass.TICKS,float]
@export var normal_weight : float = 0
@export var teleport_weight : float = 0
@export var armored_weight : float = 0
@export var massive_weight : float = 0
@export var splitter_weight : float = 0
@export var speed_weight : float = 0
@export_group("")

@export var ticks_per_spawn_cycle_modifier : int = 0
@export var set_ticks_per_spawn_cycle_instead_of_modify : bool = false
@export var seconds_between_spawn_cycles_modifier : float = 0
@export var set_seconds_between_spawn_cycles_instead_of_modify : bool = false
@export var summonsShop : bool = false
@export_enum("Music Advances or stays the same if it maxes out","Music Resets","Music Stays the Same","Music Advances or Resets if it Maxes Out") var musicChange : int = 0
enum MUSIC_CHANGE_TYPE {ADVANCES_OR_STAYS,RESET,STAYS,ADVANCES_OR_RESETS}
@export var RoundChainsToSwitchTo : Array[RoundChain] = []

func check_if_should_set_weights() -> bool:
	return tick_weight_modifiers.size() <= 0
	#return !([normal_weight,teleport_weight,armored_weight,massive_weight,splitter_weight,speed_weight].all(func(x): return x == 0))
