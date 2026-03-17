extends Resource
class_name WeaponData
@export var weapon_name : String ## the display name of the weapon
@export var weapon_object : PackedScene ## The actual weapon
@export var weapon_cost : int ## how much it costs to purchase the weapon
@export var lemon_requirement : int ## how many lemons you need to activate the weapon
@export var weapon_icon : Texture2D ## The 48x48 image that will be displayed on the button in the shop..
@export var weapon_level : WeaponInfoClass.WEAPON_LEVELS = WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON ## Defines what slot this weapon is
@export_multiline var weapon_description : String
@export_group("Weapon Button Textures")
## for weapon button texture
@export var wbt_normal : Texture2D
## for weapon button texture
@export var wbt_hover : Texture2D
## for weapon button texture
@export var wbt_pressed : Texture2D
## for weapon button texture
@export var wbt_disabled : Texture2D
## for weapon button texture
@export var wbt_selected_overlay : Texture2D
