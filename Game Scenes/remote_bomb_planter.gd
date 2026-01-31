extends Weapon

@export var bomb : PackedScene
@onready var remote : Sprite2D = $remote
@onready var bomb_display : Sprite2D = $bomb_location
var planted_bombs : int = 0
var max_bombs = 2

signal detonate



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	remote.global_position = get_global_mouse_position()
	if mouseDown:
		remote.frame = 1
	else:
		remote.frame = 0
	bomb_display.global_position = get_global_mouse_position()
	
	if planted_bombs >= max_bombs or GameManager.lemons <= 0:
		remote.visible = true
		bomb_display.visible = false
	else:
		remote.visible = false
		bomb_display.visible = true

func _on_mouse_pressed():
	if planted_bombs < max_bombs and GameManager.lemons > 0:
		var bomb_instance = bomb.instantiate()
		if bomb_instance is RemoteBomb:
			GameManager._increase_lemons(-1)
			bomb_instance.global_position = get_global_mouse_position()
			add_child.call_deferred(bomb_instance)
			detonate.connect(bomb_instance.detonate)
			planted_bombs += 1
		else:
			push_warning("Bomb Planter Instantiated something that isn't a RemoteBomb!")
			bomb_instance.queue_free()
	else:
		detonate.emit()
		planted_bombs = 0

func change_weapon():
	pass
	


func _switch_weapon(newWeapon = GameManager.popper):
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	queue_free()
