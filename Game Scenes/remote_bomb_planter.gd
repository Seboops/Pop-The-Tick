extends Weapon

@export var bomb : PackedScene
@onready var remote : Sprite2D = $remote
@onready var bomb_display : Sprite2D = $bomb_location
var planted_bombs : int = 0
var max_bombs = 2
var cost_per_bomb : int = 0

var bomb_group : StringName = "Detonate on Remote Bomb Detonation"

var is_ready : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	planted_bombs = get_tree().get_nodes_in_group(bomb_group).size()
	var not_ready = true
	for test_bomb in get_tree().get_nodes_in_group(bomb_group):
		if test_bomb is RemoteBomb:
			if !test_bomb.ready_to_detonate:
				not_ready = true
	if planted_bombs >= max_bombs and !not_ready:
		_on_timer_timeout()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	remote.global_position = get_global_mouse_position()
	if !is_ready:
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
	
	
	if !is_ready and planted_bombs >= max_bombs or GameManager.lemons <= 0:
		if ($Timer as Timer).is_stopped():
			$Timer.start()
func _on_mouse_pressed():
	if planted_bombs < max_bombs and GameManager.lemons > 0:
		var bomb_instance = bomb.instantiate()
		if bomb_instance is RemoteBomb:
			GameManager._increase_lemons(-cost_per_bomb)
			bomb_instance.global_position = get_global_mouse_position()
			get_tree().current_scene.add_child.call_deferred(bomb_instance)
			planted_bombs += 1
		else:
			push_warning("Bomb Planter Instantiated something that isn't a RemoteBomb!")
			bomb_instance.queue_free()
	else:
		if is_ready:
			detonate()
	

func change_weapon():
	pass
	

func detonate():
	is_ready = false
	for detonating in get_tree().get_nodes_in_group(bomb_group):
		if detonating.detonate:
			detonating.detonate()
	planted_bombs = 0
	if GameManager.lemons < cost_per_bomb:
		_switch_weapon()

func _switch_weapon(newWeapon = GameManager.popper):
	var spawnedWeapon = newWeapon.instantiate()
	get_parent().add_child.call_deferred(spawnedWeapon)
	queue_free()


func _on_timer_timeout() -> void:
	$ready.play()
	for test_bomb in get_tree().get_nodes_in_group(bomb_group):
		if test_bomb is RemoteBomb:
			test_bomb.ready_to_detonate = true
	is_ready = true
