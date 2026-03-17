extends Control
class_name ShopManager


var instantiatedButtons : Array[ShopButton]
@export var amountOfButtonsToSpawn : int
@onready var buttonContainer : Control = $HBoxContainer/ButtonContainer
@export var button_scenes : Dictionary[GameManagerClass.upgradeNames,PackedScene]
@onready var GameManager : GameManagerClass = GameManagerClass.get_game_manager(self)
@onready var description : Label = $Description
@onready var cost_text_control : Control = get_node("Cost Text Control")

@export var upgrade_button : PackedScene
@export var weapon_button : PackedScene
@export var leave_grapefruits_indicator : TextureRect
var bought_anything : bool = false

var selectedPurchaseType : int = -1:
	set(value):
		selectedPurchaseType = value
		selected_weapon_not_upgrade = false
var selectedWeaponType : int = -1:
	set(value):
		selectedWeaponType = value
		selected_weapon_not_upgrade = true
var selected_weapon_not_upgrade : bool = false

func _ready() -> void:
	#for buttonID : GameManagerClass.upgradeNames in availableButtonIDs:
		#
		#if GameManager.upgradeLevels[buttonID] > GameManager.purchaseAmountLimit[buttonID]:
			#if availableButtons.size() > 1: availableButtons.erase(buttonID)
	var valid_upgrades = UpgradeInformation.upgrade_data.keys().filter(GameManager.upgrade_viable)
	var strict_valid_upgrades = UpgradeInformation.upgrade_data.keys().filter(func(value): return GameManager.upgrade_viable(value,true))
	var valid_weapons = WeaponInfo.weapon_data.keys().filter(GameManager.weapon_id_viable)
	print("valid upgrades" + str(valid_upgrades))
	print("valid weapons" + str(valid_weapons))
	
	var amount_of_strict_upgrades = 1
	var amount_of_strict_upgrades_spawned = 0
	for i : int in amount_of_strict_upgrades:
		if strict_valid_upgrades.is_empty(): break
		var selectedButtonID = randi_range(0,max(strict_valid_upgrades.size()-1,0))
		var pickedButton : UpgradeInfoClass.UPGRADES = strict_valid_upgrades[selectedButtonID]
		var instantiatedButton : UpgradeButtonShop = upgrade_button.instantiate()
		instantiatedButton.upgrade_id = pickedButton
		buttonContainer.add_child.call_deferred(instantiatedButton)
		valid_upgrades.erase(pickedButton)
		strict_valid_upgrades.remove_at(selectedButtonID)
		instantiatedButton.shopManager = self
		amount_of_strict_upgrades_spawned += 1
	print("amount of strict upgrades spawned :" + str(amount_of_strict_upgrades_spawned))
	for i : int in amountOfButtonsToSpawn - amount_of_strict_upgrades_spawned:
		print("valid upgrades" + str(valid_upgrades))
		print("valid weapons" + str(valid_weapons))
		var spawn_weapons_instead_of_upgrade = randi_range(1, valid_upgrades.size()+valid_weapons.size()) > valid_upgrades.size()
		if !spawn_weapons_instead_of_upgrade:
			if valid_upgrades.size() > 0:
				var selectedButtonID = randi_range(0,valid_upgrades.size()-1)
				var pickedButton : UpgradeInfoClass.UPGRADES = valid_upgrades[selectedButtonID]
				var instantiatedButton : UpgradeButtonShop = upgrade_button.instantiate()
				instantiatedButton.upgrade_id = pickedButton
				buttonContainer.add_child.call_deferred(instantiatedButton)
				valid_upgrades.remove_at(selectedButtonID)
				instantiatedButton.shopManager = self
		else:
			if valid_weapons.size() > 0:
				var selectedButtonID = randi_range(0,valid_weapons.size()-1)
				var pickedButton : WeaponInfoClass.WEAPON_TYPES = valid_weapons[selectedButtonID]
				var instantiatedButton : WeaponButtonShop = weapon_button.instantiate()
				instantiatedButton.weapon_id = pickedButton
				buttonContainer.add_child.call_deferred(instantiatedButton)
				valid_weapons.remove_at(selectedButtonID)
				instantiatedButton.shopManager = self

func _process(_delta : float):
	if selectedPurchaseType >= 0 or selectedWeaponType >= 0:
		if selected_weapon_not_upgrade:
			var cost = WeaponInfo.weapon_data[selectedWeaponType].weapon_cost
			cost_text_control.numberToDisplay = maxi(0,cost)
		else:
			cost_text_control.numberToDisplay = maxi(0,GameManager.get_cost_of_purchase(selectedPurchaseType))
	leave_grapefruits_indicator.visible = !bought_anything
func _purchase() -> void:
	if selected_weapon_not_upgrade:
		_purchase_weapon()
		return
	if selectedPurchaseType < 0:
		description.text = "You haven't selected anything silly!".to_upper()
		return
	if GameManager.upgradeLevels[selectedPurchaseType] >= UpgradeInformation.upgrade_data[selectedPurchaseType].maximum_level:
		description.text = "You've reached the upgrade limit
		for that".to_upper()
		$BuyFail.play()
	else:
		if GameManager.grapefruits >= GameManager.get_cost_of_purchase(selectedPurchaseType):
			var success : bool = GameManager.purchase(selectedPurchaseType)
			print("success: " + str(success))
			if success:
				$BuySuccess.play()
				bought_anything = true
			else:
				$BuyFail.play()
		else:
			description.text = "Not Enough Grapefruits To Buy!".to_upper()
			$BuyFail.play()

func _purchase_weapon():
	var result : GameManagerClass.WEAPON_PURCHASE_RESULT = GameManager.purchase_weapon(selectedWeaponType)
	if result != GameManagerClass.WEAPON_PURCHASE_RESULT.SUCCESS:
		$BuyFail.play()
		match result:
			GameManagerClass.WEAPON_PURCHASE_RESULT.TOO_EXPENSIVE:
				description.text = "Not enough grapefruits to buy!".to_upper()
			GameManagerClass.WEAPON_PURCHASE_RESULT.HAS_DUPLICATE:
				description.text = "Out of stock".to_upper()
			GameManagerClass.WEAPON_PURCHASE_RESULT.SLOTS_FULL:
				description.text = "No more room for weapons!".to_upper()
	else:
		$BuySuccess.play()
		bought_anything = true
	print("weapon purchase results: " + str(result))

func _select_weapon(weapon_id : int):
	var weapon_data : WeaponData = WeaponInfo.weapon_data[weapon_id]
	selectedPurchaseType = weapon_id
	selected_weapon_not_upgrade = true
	description.text = weapon_data.weapon_description.to_upper()
	

func _leave() -> void:
	if !bought_anything:
		var grapefruits_multiplier = 0.1
		var grapefruits_baseline = 5
		GameManager.grapefruits += max(GameManager.grapefruits*grapefruits_multiplier,grapefruits_baseline)
	GameManager._onShopLeave()
	queue_free()
