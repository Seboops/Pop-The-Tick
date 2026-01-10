extends TextureButton
class_name ShopButton
@export var PurchaseType : GameManagerClass.upgradeNames
var shopManager : ShopManager
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
@export_multiline var description : String
func _process(delta: float) -> void:
	
	if GameManager.upgradeLevels[PurchaseType] >= GameManager.purchaseAmountLimit[PurchaseType]:
		disabled = true
	else:
		disabled = false

func _on_pressed() -> void:
	shopManager.description.text = description.to_upper()
	shopManager.selectedPurchaseType = PurchaseType
