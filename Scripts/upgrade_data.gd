extends Resource
class_name UpgradeData
@export var name : String
@export_multiline var description : String

@export var initial_cost : int
@export var cost_multiplier : float
@export var maximum_level : int

@export var upgrade_icon : Texture2D

@export_group("Weapon Requirement")
@export var requires_weapon : bool
@export var weapon_requirement : WeaponInfoClass.WEAPON_TYPES
