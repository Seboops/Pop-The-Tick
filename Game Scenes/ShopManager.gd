extends Control
class_name ShopManager


var instantiatedButtons : Array[ShopButton]
@export var amountOfButtonsToSpawn : int
@onready var buttonContainer : Control = $ButtonContainer
@export var buttonScenes : Array[PackedScene]
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
@onready var description : Label = $Description
@onready var cost_text_control : Control = get_node("Cost Text Control")
var selectedPurchaseType : int = -1


func _ready() -> void:
	var availableButtons = buttonScenes.duplicate()
	for availableButton : PackedScene in availableButtons:
		var instance : ShopButton = availableButton.instantiate()
		if GameManager.upgradeLevels[instance.PurchaseType] >= GameManager.purchaseAmountLimit[instance.PurchaseType]:
			availableButtons.erase(availableButton)
			print("Purchase Type % is out of stock" % instance.PurchaseType)
		instance.free()
	for i : int in amountOfButtonsToSpawn:
		print("startingSpawnReady")
		print(i)
		var pickedButton : int = randi_range(0,max(availableButtons.size() - 1,0))
		print(availableButtons.size())
		print(pickedButton)
		var instantiatedButton : ShopButton = buttonScenes[pickedButton].instantiate()
		buttonContainer.add_child.call_deferred(instantiatedButton)
		if availableButtons.size() > 1: availableButtons.remove_at(pickedButton)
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
