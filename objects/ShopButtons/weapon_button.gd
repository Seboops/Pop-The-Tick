extends TextureButton
class_name WeaponButtonShop
var shopManager : ShopManager
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)

@export var shadow_color_disabled : Color
@export var shadow_color_normal : Color
@export var shadow_color_hover : Color
@export var shadow_color_pressed : Color


@export var shadow_texture : TextureRect

@export_multiline var description : String
@export var weapon_id : WeaponInfo.WEAPON_TYPES:
	set(value):
		var main_texture : TextureRect = $ShopVisibilityMask/MainWeaponTexture
		
		print("weapon_button is " + str(value))
		weapon_id = value
		var weapon_data = WeaponInfo.weapon_data[value]
		main_texture.texture = weapon_data.weapon_icon
		shadow_texture.texture = weapon_data.weapon_icon
		description = weapon_data.weapon_description

func _process(_delta: float) -> void:
	if GameManager.weapon_slots_contain(weapon_id):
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
	shopManager.selectedWeaponType = weapon_id
