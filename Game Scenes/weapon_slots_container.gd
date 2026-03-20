extends Control
class_name WeaponSlotContainer
@export var weapon_slot_object : PackedScene
@onready var slot_levels : HBoxContainer = $"Slot Levels"
var level_one_weapons : Array[WeaponInfoClass.WEAPON_TYPES] = [WeaponInfo.WEAPON_TYPES.POPPER]
var level_two_weapons : Array[WeaponInfoClass.WEAPON_TYPES] = []

@onready var slot_container_1 : Container = $"Slot Levels/Level1"
@onready var slot_container_2 : Container = $"Slot Levels/Level2"
#unused for now, but might be nice to replace with this
@onready var slot_containers : Dictionary[WeaponInfoClass.WEAPON_LEVELS,Container] = {WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON : slot_container_1,WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON : slot_container_2}


var amount_of_level_one_slots : int = 1
var amount_of_level_two_slots : int = 3

var replacing
var replacing_with : WeaponInfoClass.WEAPON_TYPES
var replacing_level : WeaponInfoClass.WEAPON_LEVELS

var initialized : bool = false

func _ready():
	if DebugModeHandler.enableDebug and DebugModeHandler.starting_green_slot != WeaponInfoClass.WEAPON_TYPES.NOTHING:
		if level_two_weapons.size() > 0:
			level_two_weapons.set(0,DebugModeHandler.starting_green_slot)
		else:
			level_two_weapons.append(DebugModeHandler.starting_green_slot)
	update_slots()
	initialized = true

func update_slots():
	print("updating slots....")
	update_slot_container(slot_container_1,amount_of_level_one_slots,level_one_weapons,WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON)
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
	every_slot.append_array(slot_container_1.get_children().filter(func(val): return val is WeaponSlot))
	every_slot.append_array(slot_container_2.get_children().filter(func(val): return val is WeaponSlot))
	return every_slot

##slot_container : E.G. slot_container_2;
##amount_of_corresponding_slots : E.G. amount_of_level_two_slots;
##weapons_array : E.G. level_two_weapons;
func update_slot_container(slot_container : Container, amount_of_corresponding_slots : int, weapons_array : Array[WeaponInfoClass.WEAPON_TYPES],slot_level : WeaponInfoClass.WEAPON_LEVELS):
	for f in range(weapons_array.size(),amount_of_corresponding_slots):
		if slot_level == WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			weapons_array.append(WeaponInfoClass.WEAPON_TYPES.POPPER)
		else: weapons_array.append(-1)
	var i = 0
	for slot in slot_container.get_children():
		if slot is WeaponSlot:
			if i+1 > amount_of_corresponding_slots:
				slot.queue_free()
			else:
				slot.slot_manager = self
				print("slot manager set for" + str(slot))
				slot.slot_level = slot_level
				slot.slot_id_under_level = i
				print("updating slot:" + str(i) + " to id: " + str(weapons_array[i]))
				
				if weapons_array.size()-1 >= i:
					slot.update_slot.call_deferred(weapons_array[i])
				else:
					slot.update_slot.call_deferred(-1)
				i += 1
		else:
			slot.queue_free()
	var amount_unspawned = max(0,amount_of_corresponding_slots - i)
	for x in amount_unspawned:
		var spawned_slot = weapon_slot_object.instantiate()
		if spawned_slot is WeaponSlot:
			slot_container.add_child.call_deferred(spawned_slot)
			spawned_slot.slot_manager = self
			spawned_slot.slot_id_under_level = x+i 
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
			level_one_weapons = level_one_weapons.filter(func(val): return val != type)
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			level_two_weapons = level_two_weapons.filter(func(val): return val != type)
	update_slots()

func add_weapon(weapon_id : WeaponInfoClass.WEAPON_TYPES,weapon_level:WeaponInfoClass.WEAPON_LEVELS,) -> GameManagerClass.WEAPON_PURCHASE_RESULT:
	var weapon_array : Array[WeaponInfoClass.WEAPON_TYPES]
	match weapon_level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			weapon_array = level_one_weapons
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			weapon_array = level_two_weapons
		_:
			return GameManagerClass.WEAPON_PURCHASE_RESULT.SLOTS_FULL
	
	
	var was_set : bool = false
	for i in weapon_array.size():
		if weapon_array[i] < 0:
			weapon_array[i] = weapon_id
			was_set = true
			break;
		if !was_set && weapon_array.size() < amount_of_level_two_slots:
			weapon_array.append(weapon_id)
			was_set = true
	if !was_set: 
		return replace_mode(weapon_level,weapon_id)
	update_slots()
	return GameManagerClass.WEAPON_PURCHASE_RESULT.SUCCESS

func replace_mode(level_being_set: WeaponInfoClass.WEAPON_LEVELS,weapon_id : WeaponInfoClass.WEAPON_TYPES) -> GameManagerClass.WEAPON_PURCHASE_RESULT:
	if replacing: return GameManagerClass.WEAPON_PURCHASE_RESULT.SLOTS_FULL
	replacing = true
	replacing_with = weapon_id
	replacing_level = level_being_set
	var slot_container : Container = get_container_for_level(level_being_set)
	for slot in slot_container.get_children():
		if slot is WeaponSlot:
			slot.replace_mode = true
			
	return GameManagerClass.WEAPON_PURCHASE_RESULT.SUCCESS

func finish_replace_slot(slot_level : int,slot_id : int):
	get_weapon_id_array_for_level(slot_level)[slot_id] = replacing_with
	replacing = false
	update_slots()

func get_container_for_level(level : int) -> Container:
	match level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			return slot_container_1
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			return slot_container_2
		_:
			push_error("out of bounds")
			return null
func get_weapon_id_array_for_level(level : int) -> Array[WeaponInfoClass.WEAPON_TYPES]:
	match level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			return level_one_weapons
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			return level_two_weapons
		_:
			push_error("INVALID WEAPON ID ARRAY; RETURNING EMPTY")
			return []
func get_weapon_amount_for_level(level : int) -> int:
	match level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			return amount_of_level_one_slots
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			return amount_of_level_two_slots
		_:
			push_error("out of bounds")
			return 0
