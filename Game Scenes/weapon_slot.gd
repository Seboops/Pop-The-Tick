extends TextureRect
class_name WeaponSlot
@export var always_on : bool
@export var slot_level : WeaponInfoClass.WEAPON_LEVELS:
	set(value):
		slot_level = value
		texture = slot_textures[value]
@export var slot_textures : Dictionary[WeaponInfoClass.WEAPON_LEVELS,Texture2D]
@export var weapon_id : WeaponInfoClass.WEAPON_TYPES:
	set(value):
		weapon_id = value
		update_slot(weapon_id)
var weapon_data : WeaponData
var replace_mode = false
var cracked = false
var slot_id_under_level : int = -1
var slot_manager : WeaponSlotContainer
signal selected
@onready var button : TextureButton = $Button
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	weapon_data = WeaponInfo.weapon_data[weapon_id]
	texture = slot_textures[slot_level]
	if weapon_data:
		$AnimationPlayer.play("click_in (2)")

func _process(_delta : float):
	$Button/crack.visible = cracked
	if weapon_data:
		var button : TextureButton = $Button
		
		var lemons_left_to_enable = weapon_data.lemon_requirement - GameManagerClass.get_game_manager(self).lemons
		if slot_manager:
			button.disabled = lemons_left_to_enable > 0 and !(slot_manager.replacing and slot_manager.replacing_level == slot_level)
		else:
			button.disabled = lemons_left_to_enable > 0 
		if lemons_left_to_enable > 0:
			$Button/lemon_label.text = str(lemons_left_to_enable)
		else:
			$Button/lemon_label.text = ""
	else:
		$Button/lemon_label.text = ""
	if slot_manager:
		$break_indicator.visible = (slot_manager.replacing and slot_manager.replacing_level == slot_level)
	else:
		$break_indicator.visible = false
func update_slot(new_weapon_id : WeaponInfo.WEAPON_TYPES):
	var new_weapon_data : WeaponData
	if new_weapon_id < 0:
		new_weapon_data = null
	else:
		new_weapon_data = WeaponInfo.weapon_data[new_weapon_id]
	
	if new_weapon_data == weapon_data: return
	weapon_data = new_weapon_data
	update_textures()
	$AnimationPlayer.play("click_in (2)")

func update_textures():
	var button : TextureButton = $Button
	if !weapon_data:
		button.texture_normal = null
		button.texture_pressed = null
		button.texture_hover = null
		button.texture_disabled = null
		button.texture_focused = null
		return
	button.texture_normal = weapon_data.wbt_normal
	button.texture_pressed = weapon_data.wbt_pressed
	button.texture_hover = weapon_data.wbt_hover
	button.texture_disabled = weapon_data.wbt_disabled
	button.texture_focused = weapon_data.wbt_selected_overlay


func _on_button_pressed() -> void:
	if !weapon_data: return
	if slot_manager.replacing and slot_manager.replacing_level == slot_level:
		if !cracked:
			$AnimationPlayer.play("crack")
			cracked = true
			$crack_timeout.start()
		else:
			$crack_timeout.stop()
			slot_manager.finish_replace_slot(slot_level,slot_id_under_level)
			cracked = false
			$smash.play()
	else:
		var weapon = GameManagerClass.get_game_manager(self).weapon_container.get_child(0)
		if weapon is Weapon:
			weapon._switch_weapon(weapon_data.weapon_object)
		if slot_level == WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			GameManagerClass.get_game_manager(self).display_tutorial(TutorialSet.TUTORIAL_IDS.SPECIAL_WEAPONS)

func crack_timeout():
	cracked=false
