extends TextureButton
class_name WeaponButton
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)
@export var weapon : PackedScene #willberemovedlater # why though
@export_multiline var tutorial_text : String = ""
@export var lemonRequirement : int
@onready var hiddenLemonRequirement : float = lemonRequirement
@export var lemonsForPreview : int
@export var one_shot : bool
@export var isDisabled = false
@export var removed_from_game : bool = false ## for weapons that just can't make the cut; it won't appear ever 
@export var increaseMultiplier : float = 1
@export var remove_one_shot_on_upgrade : bool
@export var remove_one_shot_upgrade_ID : UpgradeInfoClass.UPGRADES
@export var one_shot_label_to_remove : TextureRect
@export var one_shot_removal_particle : CPUParticles2D
func ready():
	pressed.connect(_switchWeapon)

func _process(_delta):
	visible = (GameManager.lemons >= lemonsForPreview)
	disabled = (GameManager.lemons < lemonRequirement) || removed_from_game
	if get_node_or_null("Label") != null:
		$Label.text = str(lemonRequirement - GameManager.lemons)
		$Label.visible = GameManager.lemons < lemonRequirement
	if(DebugModeHandler.enableDebug && DebugModeHandler.allWeaponsEnabled):
		isDisabled = false
	if(isDisabled): visible = false
	
	#if remove_one_shot_on_upgrade and one_shot and GameManager.upgradeLevels[remove_one_shot_upgrade_ID] > 0:
		#one_shot = false
		#one_shot_label_to_remove.visible = false
		#one_shot_removal_particle.emitting = true

func _switchWeapon():
	if(GameManager.lemons < lemonRequirement): return
	GameManager.switch_weapon(weapon)
	hiddenLemonRequirement *= increaseMultiplier
	lemonRequirement = roundi(hiddenLemonRequirement)
	if(one_shot): isDisabled = true
