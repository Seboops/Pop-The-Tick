@tool
extends Resource
class_name RoundChain

@export_tool_button("Name Rounds") var name_rounds_button = name_rounds
@export var rounds : Array[RoundData]

func name_rounds():
	var totalTicks : int = 0
	for round : RoundData in rounds:
		var name_for_round : String = "Ticks to Reach : " + str(totalTicks)
		if round.summonsShop:
			name_for_round = "(shop) " + name_for_round
		if round.musicChange == RoundData.MUSIC_CHANGE_TYPE.RESET:
			name_for_round = "(music reset) " + name_for_round
		round.resource_name = name_for_round
		totalTicks += round.ticks_to_pop_until_next_round
