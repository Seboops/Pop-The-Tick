extends Control
@onready var hBoxContainer : HBoxContainer = $HBoxContainer
func _ready() -> void:
	var weaponButtons : Array[Node] = hBoxContainer.get_children()
	for button : Node in weaponButtons:
		if button is WeaponButton:
			button.pressed.connect($WeaponPress.play)
func _input(event: InputEvent) -> void:
	for i : int in 9:
		if event.is_action_pressed("Weapon" + str(i+1)):
			selectWeapon(i)
func _process(_delta: float) -> void:
	var weaponButtons : Array[Node] = hBoxContainer.get_children()
	for button : Node in weaponButtons:
		if button is WeaponButton:
			if button.has_focus():
				$SelectionIndicator.visible = true
				$SelectionIndicator.global_position = button.global_position
				return
	$SelectionIndicator.visible = false
func selectWeapon(id : int):
	var weaponButtons : Array[Node] = hBoxContainer.get_children()
	var i = 0
	for button : Node in weaponButtons:
		if button is WeaponButton:
			if !button.disabled and button.visible:
				if i == id:
					$SelectionIndicator.global_position = button.global_position
					button.grab_focus()
					if SettingsManager.quickWeaponSelection:
						print("button do "+ str(button.name))
						button.pressed.emit()
					$WeaponSelectSound.pitch_scale = 1+(0.05946 * i)
					$WeaponSelectSound.play()
				i += 1
