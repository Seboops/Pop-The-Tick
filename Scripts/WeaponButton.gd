extends TextureButton
@onready var GameManager = get_tree().current_scene.get_node("GameManager")
@onready var weaponToSwitchTo = get_tree().current_scene.get_node("GameManager").popper
@export var weapon : PackedScene #willberemovedlater
@export var WeaponContainer : Node2D
@export var lemonRequirement : int
@export var one_shot : bool
@export var isDisabled = false
@export var showOnLemonRequirementUnfulfilled := false
func ready():
	pressed.connect(_switchWeapon)
	weaponToSwitchTo = weapon #removelater

func _process(_delta):
	visible = !(GameManager.lemons < lemonRequirement) or showOnLemonRequirementUnfulfilled
	disabled = showOnLemonRequirementUnfulfilled and GameManager.lemons < lemonRequirement
	if(isDisabled): visible = false
	if(DebugModeHandler.enableDebug && DebugModeHandler.allWeaponsEnabled):
		isDisabled = false

func _switchWeapon():
	if(GameManager.lemons < lemonRequirement): return
	WeaponContainer.get_child(0)._switch_weapon(weapon)
	
	if(one_shot): isDisabled = true
