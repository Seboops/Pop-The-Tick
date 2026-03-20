class_name GameManagerClass
extends Node

#Save Variables
static var load_on_start : bool = false
var save_path : String = "user://game.sav"

var ticksPopped : int = 0
var total_lemons_acquired : int = 0
var total_grapefruits_spent : int = 0
var ticksCountedForRoundAdvance = 0
@export var roundChain : RoundChain
var currentRound : int = 0
var ticksUntilNextRound : int = 0
var Game_Paused = false
var lastMousePositionOnPause : Vector2


@export var music : EvolvingMusic
@onready var spawnTimer : Timer = $SpawnTimer
@onready var challengeTimer : Timer = $ChallengeTimer
@onready var rng : RandomNumberGenerator = RandomNumberGenerator.new()

enum TICKS {NORMAL,TELEPORT,ARMORED,MASSIVE,SPLITTER,SPEED,NORMAL_EGG}
@export var tick_scenes : Dictionary[TICKS,PackedScene]
@export var normalTick : PackedScene
@export var teleportTick : PackedScene
@export var armoredTick : PackedScene
@export var massiveTick : PackedScene
@export var goldenTick : PackedScene
@export var splitterTick : PackedScene
@export var speedTick : PackedScene


#Infinite Mode
var infinite_mode_enabled : bool = false
var infinite_mode_difficulty : int = 1
var infinite_mode_round_level  : int = 0
var infinite_mode_levels_per_round : int = 5

#Tick SpawningVariables
var ticksPerSpawnCycle = 1
@export var tickSpawnDirectory : Node
#Probability weights for each tick
var tickWeights : Dictionary[TICKS,float] = {TICKS.NORMAL : 3}
#special weight
var goldenWeight = 0.5

@export var HealthBar : LimeHealthBar
@export var LoseTitle : Control

var health = 5
var gameOver : bool = false

var lemonJuice = 0
var lemons = 0
@export var lemon_meter : LemonMeter
@export var LemonCounter : Label
@export var LemonSounder : PackedScene

@export var popper : PackedScene
@export var weaponButtonContainer : Control
@export var SmallTutorialText : TutorialText
@export var weapon_container : Node
@export var weapon_tutorial_text : TutorialText

@export var splat_directory : Node2D
@export var title_path : String


#Callenge Variables
@export var challengeBalloon : PackedScene
@export var challengeIcons : Array[Texture2D]
@onready var ChallengeAlert : Control = %ChallengeAlert
@onready var ChallengeDisplay : Control = %ChallengeDisplay

@export var pause_button : Control
@export var pause_menu : Control

var inChallenge : bool = false
var challengeEffect : int = 0
enum CHALLENGE_EFFECTS {NONE, FAST_TICK_MOVE, TELEPORT_ONLY,SPLATS}
var min_challenge_delay : float = 120
var max_challenge_delay : float =  300
var min_challenge_length : float = 60
var max_challenge_length : float  = 80


#Shop Variables
var yearnsForTheShop : bool = false
var inShop = false
var grapefruits : int = 5
var grapefruitsDiscovered : int = 0
@export var ShopObject : PackedScene
@export var ShopSpawnLocation : Control
#var purchaseGrapefruitCost : Array[int] = [2,5,5,100]
#var purchaseGrapefruitMultiplier : Array[float] = [1.5,1.5,1.5,0]
## The Limit of how many times you can buy an upgrade
#var purchaseAmountLimit : Array[int] = [10,9,20,1]
enum upgradeNames {PopperCooldownDecrease,HammerCooldownDecrease,MoreGoldens,NonSingleLaser}




#weapon slots
@export var weapon_slots : WeaponSlotContainer
enum WEAPON_PURCHASE_RESULT {SUCCESS,TOO_EXPENSIVE,SLOTS_FULL,HAS_DUPLICATE}

## How many upgrades you currently have, all start at 0 at the beginning of the game.
var upgradeLevels : Dictionary[UpgradeInfoClass.UPGRADES,int]

var ticksCountedForComboIndicator : int = 0
var totalOfTickPositions : Vector2 = Vector2.ZERO
var comboIndicator : PackedScene = load("res://objects/combo_indicator.tscn")

#mouse variables
var mouse_visible : bool = false
enum MOUSE_MODES {BIG,SMALL}
var mouse_mode : MOUSE_MODES = MOUSE_MODES.BIG
@export var mouse_cursor_textures : Dictionary[MOUSE_MODES,Texture2D]
@export var cursor_hotspots : Dictionary[MOUSE_MODES,Vector2]

#tutorial stuff
@export var tutorial_set : TutorialSet
@export var tutorial_display : TutorialDisplay

## yourself: the node calling the function
static func get_game_manager(yourself : Node) -> GameManagerClass:
	return yourself.get_tree().current_scene.get_node("GameManager")

# Called when the node enters the scene tree for the first time.
func _ready():
	upgradeLevels.clear()
	for key in UpgradeInformation.UPGRADES.values():
		print("initializing key:" + str(key as int))
		upgradeLevels.set(key,0)
	if load_on_start:
		if load_game(save_path) != Error.OK:
			process_round_data(roundChain.rounds[0])
	else:
		process_round_data(roundChain.rounds[0])
	load_on_start = false
	lemon_meter.juice = lemonJuice
	for i in upgradeNames:
		print("Hi")
		print(str(i))
	challengeTimer.wait_time = randf_range(min_challenge_delay,max_challenge_delay)
	print(challengeTimer.wait_time)
	challengeTimer.start()
	if(DebugModeHandler.enableDebug):
		_debugSetup()

func save() -> Error:
	var saveFile : ConfigFile = ConfigFile.new()
	
	saveFile.set_value("Ticks","ticks_popped",ticksPopped)
	saveFile.set_value("Player","lemons",lemons)
	saveFile.set_value("Player","lemon_juice",lemonJuice)
	saveFile.set_value("Player","grapefruits",grapefruits)
	saveFile.set_value("Player","upgrades",upgradeLevels)
	saveFile.set_value("Player","level_one_weapons",weapon_slots.level_one_weapons)
	saveFile.set_value("Player","level_two_weapons",weapon_slots.level_two_weapons)
	saveFile.set_value("Player","health",health)
	saveFile.set_value("Player","total_lemons_acquired",total_lemons_acquired)
	saveFile.set_value("Player","total_grapefruits_spent",total_grapefruits_spent)
	saveFile.set_value("Game","round_id",currentRound)
	saveFile.set_value("Game","music_level",music.GetLevel())
	saveFile.set_value("Game","ticks_until_next_round",ticksUntilNextRound)
	print(roundChain)
	#saveFile.set_value("Player","unlocked_weapons",what)
	
	
	
	return saveFile.save(save_path)

func load_game(path : String) -> Error:
	var saveFile : ConfigFile = ConfigFile.new()
	if !FileAccess.file_exists(path):
		return Error.ERR_FILE_NOT_FOUND
	saveFile.load(path)
	#for i in saveFile.get_value("Ticks","ticks_popped", ticksPopped):
		#_onTickPopped(-1,0,0,Vector2(0,0))
	#for i in saveFile.get_value("Ticks","amount_of_ticks", _get_alive_ticks()):
		#_spawnTick()
	ticksPopped = saveFile.get_value("Ticks","ticks_popped", ticksPopped)
	total_lemons_acquired = saveFile.get_value("Player","total_lemons_acquired",0)
	total_grapefruits_spent = saveFile.get_value("Player","total_grapefruits_spent",0)
	lemons = saveFile.get_value("Player","lemons", lemons)
	lemonJuice = saveFile.get_value("Player","lemon_juice", lemonJuice)
	lemon_meter.juice = lemonJuice
	grapefruits = saveFile.get_value("Player","grapefruits",grapefruits)
	
	
	upgradeLevels = saveFile.get_value("Player","upgrades")
	
	currentRound = saveFile.get_value("Game","round_id")
	for i : int in currentRound:
		process_round_tick_weights(roundChain.rounds[i])
	weapon_slots.level_one_weapons = saveFile.get_value("Player","level_one_weapons")
	weapon_slots.level_two_weapons = saveFile.get_value("Player","level_two_weapons")
	if weapon_slots.initialized:
		weapon_slots.update_slots()
	music.SetLevel(saveFile.get_value("Game","music_level"))
	ticksUntilNextRound = saveFile.get_value("Game","ticks_until_next_round")
	return Error.OK

func delete_save():
	DirAccess.remove_absolute("user://game.sav")

func save_and_exit():
	save()
	unpause()
	get_tree().change_scene_to_file(title_path)
	mouse_visible = true
	mouse_mode = MOUSE_MODES.BIG
	update_mouse()


func exit():
	unpause()
	get_tree().change_scene_to_file(title_path)
	mouse_visible = true
	mouse_mode = MOUSE_MODES.BIG
	update_mouse()

func _gameOver():
	gameOver = true
	music.stop()
	delete_save()
	LoseTitle.process_mode = Node.PROCESS_MODE_INHERIT
	if DebugModeHandler.enableDebug: return
	if(SaveManager.scores[0] < ticksPopped):
		SaveManager._save_score(0,ticksPopped)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if ticksCountedForComboIndicator > 1:
		#combo indicator stuff
		var combo : ComboLevelIndicator = comboIndicator.instantiate()
		get_tree().root.add_child.call_deferred(combo)
		combo.comboLevel = ticksCountedForComboIndicator
		combo.global_position = totalOfTickPositions / ticksCountedForComboIndicator
		#tutorial
		display_tutorial(TutorialSet.TUTORIAL_IDS.LEMON_JUICE)
	ticksCountedForComboIndicator = 0
	totalOfTickPositions = Vector2.ZERO

	
	if DebugModeHandler.enableDebug:
		_debugProcess()
	
	
	pause_button.visible = !(inChallenge or inShop)
	if(Input.is_action_just_pressed("Pause")):
		if Game_Paused:
			unpause()
		else:
			pause()


	if(Game_Paused || gameOver):
		mouse_mode = MOUSE_MODES.BIG
	
	
	if(HealthBar != null):
		HealthBar.health = health
		if health < 0:
			_gameOver()
		if(LoseTitle != null):
			LoseTitle.visible = gameOver
	
	if(lemon_meter != null):
		#if(lemonJuice < 0): lemonJuice = 0
		#
		#if(lemonJuice < 5 && lemons < 3): lemon_meter.modulate.a = 0.5
		#else: lemon_meter.modulate.a = 1
		#
		#
		##lemon_meter.juice = clampi(lemonJuice,0,lemon_meter.max_juice)
		if(lemonJuice > lemon_meter.max_juice):
			_increase_lemons(floori(lemonJuice as float / lemon_meter.max_juice as float))
			lemonJuice = lemonJuice % (lemon_meter.max_juice)
			lemon_meter.juice = lemonJuice
		LemonCounter.text = str(lemons)
	challengeProcess(_delta)
	if _get_alive_ticks() <= 0 and yearnsForTheShop and not inShop:
		_enterShop()
		
	update_mouse()
func update_mouse():
	if mouse_visible or inShop or Game_Paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	if inShop:
		mouse_mode = MOUSE_MODES.BIG
	Input.set_custom_mouse_cursor(mouse_cursor_textures[mouse_mode],Input.CURSOR_ARROW,cursor_hotspots[mouse_mode])
	

func toggle_pause():
	if Game_Paused:
		unpause()
	else:
		pause()

## pauses the game. 
##Properties:
## no_menu : won't bring up the pause menu if true.
func pause(no_menu : bool = false):
	Game_Paused = true
	get_tree().paused = Game_Paused
	if !no_menu:
		pause_menu.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	lastMousePositionOnPause = get_window().get_mouse_position()

func unpause():
	Game_Paused = false
	get_tree().paused = Game_Paused
	pause_menu.visible = false
	mouse_visible = true
	mouse_mode = MOUSE_MODES.SMALL
	get_window().warp_mouse(lastMousePositionOnPause)
	tutorial_display.visible = false

func process_round_data(round_to_process : RoundData):
	print("processing round: " + str(currentRound))
	ticksCountedForRoundAdvance = 0
	ticksUntilNextRound = round_to_process.ticks_to_pop_until_next_round
	print(round_to_process.check_if_should_set_weights())
	
	process_round_tick_weights(round_to_process)
	
	if round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.ADVANCES_OR_STAYS:
		music.advance_or_stay()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.RESET:
		music.resolve()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.ADVANCES_OR_RESETS:
		music.advance_or_reset()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.STAYS:
		pass
	
	
	if round_to_process.summonsShop:
		_wantShop()

func process_round_tick_weights(round_to_process : RoundData):
	if round_to_process.check_if_should_set_weights():
		if round_to_process.reset_unlisted_weights:
			tickWeights = round_to_process.tick_weight_modifiers
		else:
			tickWeights.merge(round_to_process.tick_weight_modifiers,true)
	if round_to_process.set_ticks_per_spawn_cycle_instead_of_modify:
		ticksPerSpawnCycle = round_to_process.ticks_per_spawn_cycle_modifier
	else:
		ticksPerSpawnCycle += round_to_process.ticks_per_spawn_cycle_modifier
	if round_to_process.set_seconds_between_spawn_cycles_instead_of_modify:
		spawnTimer.wait_time = round_to_process.seconds_between_spawn_cycles_modifier
	else:
		spawnTimer.wait_time += round_to_process.seconds_between_spawn_cycles_modifier

func _onTickPopped(roundID : int,lemonJuiceIncrease:int,lemonsIncrease:int,tickPositionGlobal : Vector2):
	if gameOver: return
	_increase_lemons(lemonsIncrease)
	_increase_lemon_juice(lemonJuiceIncrease)
	
	totalOfTickPositions += tickPositionGlobal
	ticksCountedForComboIndicator += 1
	if DebugModeHandler.enableDebug && DebugModeHandler.DisableDifficultyChanges: return
	
	
	
	print("you Popped the Tick!")
	ticksPopped += 1
	
	if !((roundID == currentRound || roundID == -1) && !inChallenge): return
	ticksCountedForRoundAdvance += 1
	
	if !infinite_mode_enabled:
		if ticksCountedForRoundAdvance >= ticksUntilNextRound and currentRound < roundChain.rounds.size()-1:
			currentRound += 1
			process_round_data(roundChain.rounds[currentRound])
	else:
		if ticksCountedForRoundAdvance >= ticksUntilNextRound:
			advance_endless_mode()

func advance_endless_mode():
	infinite_mode_round_level += 1
	infinite_mode_levels_per_round = 0
	
	var possible_changes : Array[String] = ["increase_tick_weight","increase_tick_spawnrate","increase_tick_quantity"]
	for i in infinite_mode_difficulty:
		match possible_changes.pick_random():
			"increase_tick_weight":
				pass
				#for tickweight in
			"increase_tick_spawnrate":
				spawnTimer.wait_time = spawnTimer.wait_time*0.8
			"increase_tick_quantity":
				ticksPerSpawnCycle += 1
		
		
		
		
		
	
	

func _increase_lemon_juice(amount : int):
	if amount < 0: 
		lemonJuice += amount
		if lemonJuice < 0:
			lemonJuice = 0
		lemon_meter.juice = lemonJuice
		return
	var amountToIncrease = amount
	$LemonJuiceSounder.increase_lemon_juice(lemonJuice,amountToIncrease)
	lemonJuice += amountToIncrease
	lemon_meter.juice = lemonJuice

func _increase_lemons(amount : int,fromShop : bool = false):
	if amount <= 0:
		if (not inShop) or fromShop: 
			lemons += amount
		if lemons < 0:
			lemons = 0
		return
	total_lemons_acquired += 1
	#var sfx : AudioStreamPlayer = LemonSounder.instantiate()
	#add_child.call_deferred(sfx)
	#sfx.amount = amount
	#LemonSounder.onPlayed.connect(_on_lemon_sounder_started_sound)
	var amountProcess = amount
	if inChallenge:
		amountProcess *= 2
	grapefruits += amountProcess
	$LemonSounder._add_lemons(amountProcess)
	display_tutorial(TutorialSet.TUTORIAL_IDS.EARNING_LEMONS)

func decrease_grapefruits(amount : int):
	total_grapefruits_spent -= min(grapefruits,amount)
	grapefruits = max(0,grapefruits - amount)
func _on_lemon_sounder_started_sound():
	lemons += 1

func _onHurtPlayer(dealDamage : int):
	#check invincible cheat
	if DebugModeHandler.invincible && DebugModeHandler.enableDebug: return
	#decrease damage and play hurt sound
	health -= 1
	HealthBar.on_hurt()

func _spawnTick(spawnPosition : Vector2 = Vector2.INF, include : Array[TICKS] = [],amount_override : int = -1):
	if(Game_Paused or inShop or yearnsForTheShop): return
	
	var tick_weights_duplicate = tickWeights.duplicate()
	var ticks = tick_scenes.duplicate()
	#var tickOptions : Array[PackedScene]
	#for i in normalWeight:
		#tickOptions.append(normalTick)
	#for i in teleportWeight:
		#tickOptions.append(teleportTick)
	#for i in armoredWeight:
		#tickOptions.append(armoredTick)
	#for i in massiveWeight:
		#tickOptions.append(massiveTick)
	#for i in splitterWeight:
		#tickOptions.append(splitterTick)
	#if(tickOptions.size() <= 0): return
	
	if(include.size() > 0):
		var tick_weights_included : Dictionary[TICKS,float]
		for included_key in include:
			tick_weights_included.set(included_key,tick_weights_duplicate.get(included_key,1))
		tick_weights_duplicate = tick_weights_included
	var amountOfTicks = ticksPerSpawnCycle
	if challengeEffect == CHALLENGE_EFFECTS.TELEPORT_ONLY:
		amountOfTicks += 2
	if amount_override > 0:
		amountOfTicks = amount_override
	
	
	for i in round(randf_range(1,amountOfTicks)):
		
		#var chosenTick = tickOptions.pick_random()
		print(ticks.values())
		var chosenTick = ticks[
		tick_weights_duplicate.keys()[ rng.rand_weighted(tick_weights_duplicate.values()) ]
		]
		
		print(tick_weights_duplicate.values())
		
		#Challenge Overrides
		if challengeEffect == CHALLENGE_EFFECTS.TELEPORT_ONLY:
			chosenTick = teleportTick
		#Upgrade Stuff
		var goldenWeightProcess = goldenWeight + (upgradeLevels[UpgradeInfoClass.UPGRADES.MORE_GOLDENS] * 0.5) 
		if(randf_range(0,100) < goldenWeightProcess ): chosenTick = goldenTick
		if chosenTick == null: return
		var spawnedTick = chosenTick.instantiate()
		tickSpawnDirectory.add_child.call_deferred(spawnedTick)
		
		#I moved this to tick code but hopefully it gets overriden for giant ticks spawning thhem.
		if spawnPosition != Vector2.INF:
			spawnedTick.override_spawn_location = true
			spawnedTick.spawn_location_override = spawnPosition
		spawnedTick.roundID = currentRound
	
	
func _golden_tick_dead():
	var availableActions = range(4)
	
	#if weaponButtonContainer.get_node("FusionGunButton").isDisabled == false: 
		#availableActions.erase(1) 
	if weaponButtonContainer.get_node("LaserCannonButton").isDisabled == false:
		availableActions.erase(1) 
	if weaponButtonContainer.get_node("AeroNeedleButton").isDisabled == false:
		availableActions.erase(2) 
	if health >= HealthBar.maxHealth:
		availableActions.erase(3)
	
	var action = availableActions.pick_random()
	if action == 0: _increase_lemons(10)
	#if action == 1: weaponButtonContainer.get_node("FusionGunButton").isDisabled = false 
	if action == 1: weaponButtonContainer.get_node("LaserCannonButton").isDisabled = false 
	if action == 2: weaponButtonContainer.get_node("AeroNeedleButton").isDisabled = false 
	if action == 3: health += 1
	
	$GoldenTickSound.play()
func _debugSetup():
	if DebugModeHandler.infiniteLemons:
		lemons = 9999999999
	if DebugModeHandler.ChangeTickWeights:
		print("debug changing weights")
		var dbWeights = DebugModeHandler.tickWeights
		var ids := DebugModeHandler.tickID
		tickWeights.set(TICKS.NORMAL,dbWeights[ids.normal])
		tickWeights.set(TICKS.TELEPORT,dbWeights[ids.teleport])
		tickWeights.set(TICKS.ARMORED,dbWeights[ids.armored])
		tickWeights.set(TICKS.MASSIVE,dbWeights[ids.giant])
		tickWeights.set(TICKS.SPLITTER,dbWeights[ids.splitter])
		goldenWeight = dbWeights[ids.golden]
	if DebugModeHandler.changeSpawnTime:
		spawnTimer.wait_time = DebugModeHandler.tickSpawnTime
		spawnTimer.start()
	for i in range(DebugModeHandler.poppedTicks):
		_onTickPopped(-1,0,0,Vector2.ZERO)
	if DebugModeHandler.TenSecondChallengeDelay:
		min_challenge_delay = 10
		max_challenge_delay = 10
		challengeTimer.wait_time = randf_range(min_challenge_delay,max_challenge_delay)
		challengeTimer.start()
	_increase_lemons(DebugModeHandler.lemonsStartOutWith)
	
func _debugProcess():
	if DebugModeHandler.infiniteLemons:
		lemons = 9999999999
	if DebugModeHandler.changeSpawnTime:
		spawnTimer.wait_time = DebugModeHandler.tickSpawnTime
	if DebugModeHandler.AlwaysShop:
		_wantShop()
func challengeProcess(delta : float):
	if inChallenge and challengeEffect == CHALLENGE_EFFECTS.FAST_TICK_MOVE:
		Tick.moveSpeedStaticMultiplierForChallenge = 2
	else:
		Tick.moveSpeedStaticMultiplierForChallenge = 1

func _startEventDecorations():
	music.StartBattleSong()
	var AlertIcon : TextureRect = ChallengeAlert.get_node("Icon")
	var DisplayIcon : TextureRect = ChallengeDisplay.get_node("Icon")
	AlertIcon.texture = challengeIcons[challengeEffect]
	DisplayIcon.texture = challengeIcons[challengeEffect]
	ChallengeAlert.visible = true
	ChallengeDisplay.visible = true
	var AlertPlayer : AnimationPlayer = ChallengeAlert.get_node("AnimationPlayer")
	AlertPlayer.play("pop_in")
	var DisplayPlayer : AnimationPlayer = ChallengeDisplay.get_node("AnimationPlayer")
	DisplayPlayer.play("appear")
	#DisplayPlayer.animation_set_next(DisplayPlayer.autoplay,"inbetween")
	pause_button.visible = false

func _endEventDecorations():
	music.EndBattleSong()
	var DisplayPlayer : AnimationPlayer = ChallengeDisplay.get_node("AnimationPlayer")
	DisplayPlayer.play_backwards(DisplayPlayer.autoplay)
	pause_button.visible = true


func _on_challenge_timer_timeout() -> void:
	if inChallenge:
		end_challenge()
		return
	print("spawning a new balloon")
	var new_challenge_balloon = challengeBalloon.instantiate()
	get_tree().root.add_child.call_deferred(new_challenge_balloon)
	if new_challenge_balloon is ChallengeBalloon:
		new_challenge_balloon.start_challenge.connect(start_challenge)
		new_challenge_balloon.balloon_timeout.connect(challenge_balloon_timeout)

func challenge_balloon_timeout():
	if !inChallenge:
		challengeTimer.wait_time = randf_range(min_challenge_delay,max_challenge_delay)
		challengeTimer.start()

func start_challenge():
	if !inChallenge:
		display_tutorial(TutorialSet.TUTORIAL_IDS.CHALLENGE)
		inChallenge = true
		challengeEffect = randi_range(1,CHALLENGE_EFFECTS.size()-1) #lower limit is 1 because 0 stands for no challenge
		print("challengeEffect: " + str(challengeEffect))
		_startEventDecorations()
		challengeTimer.wait_time = randf_range(min_challenge_length,max_challenge_length)
		startChallengeEffects()
		challengeTimer.start()


func end_challenge():
	if inChallenge:
		inChallenge = false
		_endEventDecorations()
		endChallengeEffects()
		challengeEffect = CHALLENGE_EFFECTS.NONE
		challengeTimer.wait_time = randf_range(min_challenge_delay,max_challenge_delay)
		challengeTimer.start()

func startChallengeEffects():
	pass
func endChallengeEffects():
	pass

func _enterShop():
	if gameOver: return
	var shop = ShopObject.instantiate()
	ShopSpawnLocation.add_child(shop)
	inShop = true
	

func get_cost_of_purchase(purchaseType : UpgradeInfoClass.UPGRADES):
	var upgrade_data = UpgradeInformation.upgrade_data[purchaseType]
	
	return floori(pow(upgrade_data.cost_multiplier,upgradeLevels[purchaseType])*upgrade_data.initial_cost)

func purchase(purchaseType : UpgradeInfoClass.UPGRADES) -> bool:
	if grapefruits < get_cost_of_purchase(purchaseType): return false
	if upgradeLevels[purchaseType] >= UpgradeInformation.upgrade_data[purchaseType].maximum_level: return false
	decrease_grapefruits(get_cost_of_purchase(purchaseType))
	upgradeLevels[purchaseType] += 1
	return true

## tries to purchase a weapon of a certain ID. If it is too expensive, 
func purchase_weapon(weapon_id : WeaponInfo.WEAPON_TYPES) -> WEAPON_PURCHASE_RESULT:
	var purchasing_weapon_data : WeaponData = WeaponInfo.weapon_data[weapon_id]
	if purchasing_weapon_data.weapon_cost > grapefruits:
		return  WEAPON_PURCHASE_RESULT.TOO_EXPENSIVE
	match purchasing_weapon_data.weapon_level:
		WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
			if weapon_slots.level_one_weapons.has(weapon_id):
				return WEAPON_PURCHASE_RESULT.HAS_DUPLICATE
		WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
			if weapon_slots.level_two_weapons.has(weapon_id):
				return WEAPON_PURCHASE_RESULT.HAS_DUPLICATE
			
	weapon_slots.add_weapon(weapon_id,purchasing_weapon_data.weapon_level)
	weapon_slots.update_slots()
	decrease_grapefruits(purchasing_weapon_data.weapon_cost)
	return WEAPON_PURCHASE_RESULT.SUCCESS

func weapon_slots_contain(weapon_id : WeaponInfo.WEAPON_TYPES):
	if weapon_slots.level_one_weapons.has(weapon_id): return true
	if weapon_slots.level_two_weapons.has(weapon_id): return true
	return false
func weapon_id_viable(weapon_id : WeaponInfoClass.WEAPON_TYPES) -> bool:
	var viability_weapon_data : WeaponData = WeaponInfo.weapon_data[weapon_id]
	if weapon_slots.level_one_weapons.has(weapon_id): 
		print("level 1 weapon is duplicated")
		return false
	if weapon_slots.level_two_weapons.has(weapon_id): 
		print("level_two_weapons has weapon_id")
		return false
	
	if viability_weapon_data.weapon_level == WeaponInfoClass.WEAPON_LEVELS.DEFAULT_WEAPON:
		if weapon_slots.level_one_weapons.has(weapon_id):
			print("already has weapon")
			return false
	if viability_weapon_data.weapon_level == WeaponInfoClass.WEAPON_LEVELS.SPECIAL_WEAPON:
		#if weapon_slots.level_two_weapons.filter(func(val) -> bool: return val >= 0).size() >= weapon_slots.amount_of_level_two_slots:
			#print("weapon slots full, " + str(weapon_slots.level_two_weapons.filter(func(val) -> bool: return val >= 0).size()))
			#return false
		if weapon_slots.level_two_weapons.has(weapon_id):
			print("already has weapon")
			return false

	return true
## strict means it will try to account for grapefruit balance
func upgrade_viable(upgrade_id : UpgradeInfoClass.UPGRADES, strict : bool = false) -> bool:
	var viability_upgrade_data : UpgradeData = UpgradeInformation.upgrade_data[upgrade_id]
	if upgradeLevels[upgrade_id] > viability_upgrade_data.maximum_level:
		return false
	if viability_upgrade_data.requires_weapon:
		var weapon_required = viability_upgrade_data.weapon_requirement
		var contains : bool = false
		if weapon_slots.level_one_weapons.has(weapon_required): contains = true
		if weapon_slots.level_two_weapons.has(weapon_required): contains = true
		if !contains: return false
	
	if strict:
		print("testing strict upgrade cost:" + str(get_cost_of_purchase(upgrade_id)) + ". current grapefruits:" + str(grapefruits))
		
		if get_cost_of_purchase(upgrade_id) > grapefruits:
			print('strict upgrade too expensive')
			return false
	return true

func _onShopLeave():
	if save() == Error.OK:
		SmallTutorialText.tutorial_text = "GAME SAVED!"
	else:
		SmallTutorialText.tutorial_text = "ERROR OCCURED DURING SAVE"
	challengeTimer.paused = false
	inShop = false
	yearnsForTheShop = false
	display_tutorial(TutorialSet.TUTORIAL_IDS.GRAPEFRUITS)

func _wantShop():
	if inShop: return
	challengeTimer.paused = true
	yearnsForTheShop = true

func _get_alive_ticks() -> int:
	var output : int = 0
	for tick : Node2D in tickSpawnDirectory.get_children():
		if tick.dead == false:
			output += 1
	return output


func _tick_boost_timeout() -> void:
	$"TicksAboutToBoostGrow (For Challenge)".play()


func _tick_boost() -> void:
	$TickBoostSound.play()

func display_tutorial(tutorial_id : TutorialSet.TUTORIAL_IDS, force : bool = false):
	var tutorials_retrieved : Dictionary[TutorialSet.TUTORIAL_IDS,bool] = TutorialProgressManager.tutorials_seen
	if tutorials_retrieved.has(tutorial_id):
		if (!force and tutorials_retrieved[tutorial_id]): return
	pause(true)
	tutorial_display.tutorial_data = tutorial_set.tutorials[tutorial_id]
	tutorial_display.visible = true
	tutorials_retrieved[tutorial_id] = true
	TutorialProgressManager.tutorials_seen = tutorials_retrieved

func switch_weapon(weapon : PackedScene):
	weapon_container.get_child(0)._switch_weapon(weapon)
	#weapon_tutorial_text.tutorial_text = tutorial_text
