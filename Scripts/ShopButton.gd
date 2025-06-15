extends TextureButton
class_name ShopButton
@export var PurchaseType : int
@export var shopManager : ShopManager
@onready var GameManager : GameManagerClass = get_tree().current_scene.get_node("GameManager")
@export_multiline var description : String
func _ready() -> void:
	if GameManager.lemons < GameManager.purchaseLemonCost[PurchaseType]:
		disabled = true
	else:
		disabled = false

func _on_pressed() -> void:
	shopManager.description.text = description
	shopManager.selectedPurchaseType = PurchaseType
