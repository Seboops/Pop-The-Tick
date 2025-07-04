extends Control

func _input(event: InputEvent) -> void:
	for i : int in 9:
		if event.is_action_pressed("Weapon" + str(i+1)):
			selectWeapon(i)

func selectWeapon(id : int):
	pass
