extends Weapon
@export var missile_tracking_indicator : PackedScene
@export var missile : PackedScene
@onready var remote_sprite : AnimatedSprite2D = $Remote
var tick_areas_detected : Array[Area2D]
var missile_objects : Array[Rocket]
var tracking_indicators : Array[MissileTrackingIndicator]
var max_ticks : int = 4
var cooldown_for_detect : float = 0 
var detection_cooldown_amount : float = 0.1
var lemon_cost_per_rocket : int = 1

var tracked_any_ticks : bool = false
var allow_targeting : bool = false

@export var missile_group : StringName = "Missiles (for missile launcher)"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for potential_rocket in get_tree().get_nodes_in_group(missile_group):
		if potential_rocket is Rocket:
			missile_objects.append(potential_rocket)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	cooldown_for_detect = maxf(cooldown_for_detect - delta,-1)
	remote_sprite.global_position = get_global_mouse_position()
	var couldnt_target = false
	if !allow_targeting:
		couldnt_target = true
	allow_targeting = true
	var active_rockets = 0
	for i in get_tree().get_nodes_in_group(missile_group):
		if i.visible:
			active_rockets += 1
	#add support for this later
	if active_rockets >= 1:#max_ticks + GameManager.upgradeLevels[UpgradeInfoClass.UPGRADES.MISSILE_LAUNCHER_MORE_TARGETS]:
		allow_targeting = false
	if allow_targeting and couldnt_target:
		$ready.play()
	if mouseDown and allow_targeting:
		remote_sprite.animation = "targeting"
		for tick in get_ticks_in_area($Remote/Area2D,null):
			if cooldown_for_detect <= 0 and tick_areas_detected.size() < max_ticks + GameManager.upgradeLevels[UpgradeInfoClass.UPGRADES.MISSILE_LAUNCHER_MORE_TARGETS] and !tick_areas_detected.has(tick) and lemon_cost_per_rocket<GameManager.lemons :
				tracked_any_ticks = true
				GameManager._increase_lemons(-lemon_cost_per_rocket)
				
				tick_areas_detected.append(tick)
				if missile_objects.size() < tick_areas_detected.size():
					var missile_inst = missile.instantiate()
					if missile_inst is Rocket:
						get_tree().root.add_child.call_deferred(missile_inst)
						missile_inst.visible = false
						missile_inst.process_mode = Node.PROCESS_MODE_DISABLED
						if tick:
							missile_inst.target = tick
						missile_objects.append(missile_inst)
					else:
						missile_inst.queue_free()
						missile_objects.append(null)
						assert(false,"MISSILE OBJECT IS NOT A MISSILE. THIS WILL CAUSE ISSUES")
				$AudioStreamPlayer.play()
				var instantiated_tracking_indicator = missile_tracking_indicator.instantiate()
				if instantiated_tracking_indicator is MissileTrackingIndicator:
					cooldown_for_detect = detection_cooldown_amount
					add_child.call_deferred(instantiated_tracking_indicator)
					instantiated_tracking_indicator.target = tick
					tracking_indicators.append(instantiated_tracking_indicator)
				else:
					instantiated_tracking_indicator.queue_free()
	else:
		if allow_targeting:
			remote_sprite.animation = "default"
		else:
			remote_sprite.animation = "reloading"
		if tracked_any_ticks:
			tracked_any_ticks = false
			allow_targeting = false
		if tracking_indicators.size() > 0:
			for indicator in tracking_indicators:
				indicator.remove = true
		tracking_indicators.clear()
		var rocket_id : int = 0
		for tick in tick_areas_detected:
			if tick:
				missile_objects[rocket_id].target = tick
				missile_objects[rocket_id].visible = true
				missile_objects[rocket_id].process_mode = Node.PROCESS_MODE_INHERIT
				missile_objects[rocket_id].reset()
		tick_areas_detected.clear()
		if GameManager.lemons <=0: _switch_weapon()
func _switch_weapon(newWeapon = get_default_weapon()):
	var spawnedWeapon = newWeapon.instantiate() 
	get_parent().add_child.call_deferred(spawnedWeapon)
	queue_free()
