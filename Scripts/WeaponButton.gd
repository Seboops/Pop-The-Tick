extends TextureButton
@onready var GameManager = %GameManager
@onready var weaponToSwitchTo = get_tree().current_scene.get_node("GameManager").popper
@export var weapon : PackedScene #willberemovedlater
@export var WeaponContainer : Node2D
@export var lemonRequirement : int
@onready var hiddenLemonRequirement : float = lemonRequirement
@export var lemonsForPreview : int
@export var one_shot : bool
@export var isDisabled = false
@export var increaseMultiplier : float = 1
func ready():
	pressed.connect(_switchWeapon)
	weaponToSwitchTo = weapon #removelater

func _process(_delta):
	var enoughLemons = GameManager.lemons >= lemonRequirement
	visible = !(GameManager.lemons < lemonsForPreview)
	disabled = GameManager.lemons < lemonRequirement
	if get_node_or_null("Label") != null:
		$Label.text = str(lemonRequirement - GameManager.lemons)
		$Label.visible = GameManager.lemons < lemonRequirement
	if(isDisabled): visible = false
	if(DebugModeHandler.enableDebug && DebugModeHandler.allWeaponsEnabled):
		isDisabled = false

func _switchWeapon():
	if(GameManager.lemons < lemonRequirement): return
	WeaponContainer.get_child(0)._switch_weapon(weapon)
	hiddenLemonRequirement *= increaseMultiplier
	lemonRequirement = roundi(hiddenLemonRequirement)
	if(one_shot): isDisabled = true
