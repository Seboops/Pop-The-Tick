extends TextureButton
class_name UpgradeButtonShop
var shopManager : ShopManager
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)

@export var shadow_color_disabled : Color
@export var shadow_color_normal : Color
@export var shadow_color_hover : Color
@export var shadow_color_pressed : Color

@export var shadow_texture : TextureRect

@export_multiline var description : String
@export var upgrade_id : UpgradeInfoClass.UPGRADES:
	set(value):
		var main_texture : TextureRect = $ShopVisibilityMask/MainUpgradeTexture
		
		upgrade_id = value
		var upgrade_data = UpgradeInformation.upgrade_data[value]
		main_texture.texture = upgrade_data.upgrade_icon
		shadow_texture.texture = upgrade_data.upgrade_icon
		description = upgrade_data.description

func _process(_delta) -> void:
	if GameManager.upgradeLevels[upgrade_id] >= UpgradeInformation.upgrade_data[upgrade_id].maximum_level:
		disabled = true
	else:
		disabled = false

	if disabled:
		shadow_texture.modulate = shadow_color_disabled
	else:
		if button_pressed:
			shadow_texture.modulate = shadow_color_pressed
		else:
			if is_hovered():
				shadow_texture.modulate = shadow_color_hover
			else:
				shadow_texture.modulate = shadow_color_normal

func _on_pressed() -> void:
	shopManager.description.text = description.to_upper()
	shopManager.selectedPurchaseType = upgrade_id
