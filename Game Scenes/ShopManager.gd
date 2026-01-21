extends Control
class_name ShopManager


var instantiatedButtons : Array[ShopButton]
@export var amountOfButtonsToSpawn : int
@onready var buttonContainer : Control = $ButtonContainer
@export var button_scenes_in_upgrade_id_order : Array[PackedScene]
@export var button_scenes : Dictionary[GameManagerClass.upgradeNames,PackedScene]
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
@onready var description : Label = $Description
@onready var cost_text_control : Control = get_node("Cost Text Control")
var selectedPurchaseType : int = -1


func _ready() -> void:
	var availableButtons : Dictionary[GameManagerClass.upgradeNames,PackedScene] = button_scenes.duplicate()
	var availableButtonIDs = button_scenes.keys()
	var availableButtonIDsReversed = availableButtonIDs
	availableButtonIDsReversed.reverse()
	for buttonID : GameManagerClass.upgradeNames in availableButtonIDsReversed:
		print("Removing Shop Buttons by purchase amount limit")
		print("checking button: " + str(buttonID))
		
		if GameManager.upgradeLevels[buttonID] > GameManager.purchaseAmountLimit[buttonID]:
			print("removing button " + str(buttonID))
			if availableButtons.size() > 1: availableButtons.erase(buttonID)
	for i : int in amountOfButtonsToSpawn:
		print("startingSpawnReady")
		print(i)
		var pickedButton : int = availableButtons.keys().pick_random()
		print("amount of available Buttons:" + str(availableButtons.size()))
		print("picked button ID:" + str(pickedButton))
		var instantiatedButton : ShopButton = availableButtons[pickedButton].instantiate()
		buttonContainer.add_child.call_deferred(instantiatedButton)
		if availableButtons.size() > 1: availableButtons.erase(pickedButton)
		print("available buttons remaining:" + str(availableButtons))
		instantiatedButton.shopManager = self

func _process(_delta : float):
	if selectedPurchaseType >= 0:
		cost_text_control.numberToDisplay = maxi(0,GameManager.purchaseGrapefruitCost[selectedPurchaseType])

func _purchase() -> void:
	if selectedPurchaseType < 0:
		description.text = "You haven't selected anything silly!".to_upper()
		return
	if GameManager.upgradeLevels[selectedPurchaseType] >= GameManager.purchaseAmountLimit[selectedPurchaseType]:
		description.text = "You've reached the upgrade limit
		for that".to_upper()
		$BuyFail.play()
	else:
		print("testingPurchases")
		print(GameManager.lemons)
		print(GameManager.purchaseGrapefruitCost[selectedPurchaseType])
		print(selectedPurchaseType)
		if GameManager.grapefruits >= GameManager.purchaseGrapefruitCost[selectedPurchaseType]:
			var success : bool = GameManager.purchase(selectedPurchaseType)
			print("success: " + str(success))
			if success:
				$BuySuccess.play()
			else:
				$BuyFail.play()
		else:
			description.text = "Not Enough Grapefruits To Buy!".to_upper()
			$BuyFail.play()


func _leave() -> void:
	GameManager._onShopLeave()
	queue_free()
