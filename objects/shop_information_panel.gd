extends Panel
@export var weapon_title : Label
@export var weapon_icon : TextureRect
@export var cost_text : Label
@export var description : RichTextLabel
@export var lemons_required_to_activate : Label
@export var shop : ShopManager


@onready var game_manager : GameManagerClass = GameManagerClass.get_game_manager(self)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shop.selected_weapon_not_upgrade:
		if shop.selectedWeaponType >= 0:
			var weapon_data : WeaponData = WeaponInfo.weapon_data[shop.selectedWeaponType]
			lemons_required_to_activate.get_parent().visible = true
			lemons_required_to_activate.text = "Lemons required to activate:" + str(weapon_data.lemon_requirement)
			weapon_title.text = weapon_data.weapon_name
			weapon_icon.texture = weapon_data.weapon_icon
			cost_text.text = "NEEDED:" + str(weapon_data.weapon_cost)
			description.text = weapon_data.weapon_description
		
	else:
		if shop.selectedPurchaseType >= 0:
			lemons_required_to_activate.get_parent().visible = false
			var upgrade_data : UpgradeData = UpgradeInformation.upgrade_data[shop.selectedPurchaseType]
			weapon_title.text = upgrade_data.name
			weapon_icon.texture = upgrade_data.upgrade_icon
			cost_text.text = "NEEDED:" + str(game_manager.get_cost_of_purchase(shop.selectedPurchaseType))
			description.text = upgrade_data.description
