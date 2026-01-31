extends Control
class_name WeaponSlotContainer
@export var weapon_slot_object : PackedScene
@onready var slot_levels : HBoxContainer = $"Slot Levels"
var level_one_weapon : WeaponInfo.WEAPON_TYPES = WeaponInfo.WEAPON_TYPES.POPPER
var level_two_weapons : Array[WeaponInfoClass.WEAPON_TYPES] = []

@onready var slot1 : WeaponSlot = $"Slot Levels/DefaultSlot"
@onready var slot_container_2 : Container = $"Slot Levels/Level2"



var amount_of_level_two_slots : int = 3

func _ready():
	update_slots()

func update_slots():
	print("updating slots....")
	slot1.update_slot(level_one_weapon)
	update_slot_container(slot_container_2,amount_of_level_two_slots,level_two_weapons,WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON)

func _input(event: InputEvent) -> void:
	for i : int in 9:
		if event.is_action_pressed("Weapon" + str(i+1)):
			selectWeapon(i)

func selectWeapon(id : int):
	var every_slot = get_every_slot()
	var i = 0
	for slot : WeaponSlot in every_slot:
		#if !button.disabled and button.visible:
		if slot.visible:
			if i == id:
				$SelectionIndicator.global_position = slot.global_position
				slot.button.grab_focus()
				if SettingsManager.quickWeaponSelection:
					print("button do "+ str(slot.name))
					slot.button.pressed.emit()
				$WeaponSelectSound.pitch_scale = 1+(0.05946 * i)
				$WeaponSelectSound.play()
			i += 1

func _process(_delta: float) -> void:
	var every_slot : Array[WeaponSlot] = get_every_slot()
	for slot : WeaponSlot in every_slot:
		if slot.button.has_focus():
			$SelectionIndicator.visible = true
			$SelectionIndicator.global_position = slot .global_position
			return
	$SelectionIndicator.visible = false
	

func get_every_slot() -> Array[WeaponSlot]:
	var every_slot : Array[WeaponSlot]
	every_slot.append(slot1)
	every_slot.append_array(slot_container_2.get_children().filter(func(val): return val is WeaponSlot))
	return every_slot

##slot_container : E.G. slot_container_2;
##amount_of_corresponding_slots : E.G. amount_of_level_two_slots;
##weapons_array : E.G. level_two_weapons;
func update_slot_container(slot_container : Container, amount_of_corresponding_slots : int, weapons_array : Array[WeaponInfoClass.WEAPON_TYPES],slot_level : WeaponInfoClass.WEAPON_LEVELS):
	for f in range(weapons_array.size(),amount_of_corresponding_slots):
		weapons_array.append(-1)
	var i = 0
	for slot in slot_container.get_children():
		if slot is WeaponSlot:
			if i+1 > amount_of_corresponding_slots:
				slot.queue_free()
			else:
				slot.slot_level = slot_level
				print("updating slot:" + str(i) + " to id: " + str(weapons_array[i]))
				
				if weapons_array.size()-1 >= i:
					slot.update_slot.call_deferred(weapons_array[i])
				else:
					slot.update_slot.call_deferred(-1)
				i += 1
	var amount_unspawned = max(0,amount_of_corresponding_slots - i)
	for x in amount_unspawned:
		var spawned_slot = weapon_slot_object.instantiate()
		if spawned_slot is WeaponSlot:
			slot_container.add_child.call_deferred(spawned_slot)
			
			var desired_index = x+i
			if weapons_array.size()-1 >= desired_index:
				print("new slot has a new ID of" + str(weapons_array[x+i]))
				spawned_slot.update_slot.call_deferred(weapons_array[x + i])
				spawned_slot.slot_level = slot_level
			else:
				spawned_slot.update_slot.call_deferred(-1)
		else:
			push_error("Weapon Slot object invalid!")
			spawned_slot.queue_free()

func get_data(index : WeaponInfo.WEAPON_TYPES) -> WeaponData:
	return WeaponInfo.weapon_data[index]

func remove_weapon_from_all_slots(type : WeaponInfo.WEAPON_TYPES):
	var weapon_data = WeaponInfo.weapon_data[type]
	match weapon_data.weapon_level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			level_one_weapon = type
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			level_two_weapons = level_two_weapons.filter(func(val): return val != type)
	update_slots()
