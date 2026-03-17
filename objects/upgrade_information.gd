extends Node
class_name UpgradeInfoClass
enum UPGRADES {POPPER_COOLDOWN_DECREASE,HAMMER_COOLDOWN_DECREASE,MORE_GOLDENS,LASER_BOUNCES,MISSILE_LAUNCHER_MORE_TARGETS}
@export var upgrade_data : Dictionary[UPGRADES,UpgradeData]

## checks if an uprade can appear in shop
##
## PROPERTIES:
##
##game_manager : GameManagerClass ---- the GameManager, for checking upgrade levels.
##upgrade : UpgradeInfo.UPGRADES ---- Which upgrade to check
func check_valid_upgrade(game_manager : GameManagerClass, upgrade : int) -> bool:
	var data = upgrade_data[upgrade]
	
	if !game_manager.upgradeLevels >= data.maximum_level: return false
	
	return true
