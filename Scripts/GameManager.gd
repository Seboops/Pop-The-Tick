class_name GameManagerClass
extends Node
var ticksPopped = 0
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

@export var normalTick : PackedScene
@export var teleportTick : PackedScene
@export var armoredTick : PackedScene
@export var massiveTick : PackedScene
@export var goldenTick : PackedScene
@export var splitterTick : PackedScene
@export var speedTick : PackedScene

#Tick SpawningVariables
var ticksPerSpawnCycle = 1
@export var tickSpawnDirectory : Node
#Probability weights for each tick
var normalWeight = 3
var teleportWeight = 0
var armoredWeight = 0
var massiveWeight = 0
var splitterWeight = 0
var speedWeight = 0
#special weight
var goldenWeight = 0.5

@export var HealthBar : LimeHealthBar
@export var LoseTitle : Control
@export var BigCursor : Texture2D
@export var SmallCursor : Texture2D
var health = 5
var gameOver = false

var lemonPower = 5
var lemons = 0
@export var lemon_meter : LemonMeter
@export var LemonCounter : Label
@export var LemonSounder : PackedScene

@export var popper : PackedScene
@export var weaponButtonContainer : Control

@export var splat_directory : Node2D



#Callenge Variables
@export var challengeBalloon : PackedScene
@export var challengeIcons : Array[Texture2D]
@onready var ChallengeAlert : Control = %ChallengeAlert
@onready var ChallengeDisplay : Control = %ChallengeDisplay

var inChallenge : bool = false
var challengeEffect : int = 0
enum CHALLENGE_EFFECTS {NONE, FAST_TICK_MOVE, TELEPORT_ONLY}
var min_challenge_delay : float = 120
var max_challenge_delay : float =  300
var min_challenge_length : float = 60
var max_challenge_length : float  = 80

#Shop Variables
var yearnsForTheShop : bool = false
var inShop = false
var grapefruits : int
var grapefruitsDiscovered : int
@export var ShopObject : PackedScene
@export var ShopSpawnLocation : Control
var purchaseGrapefruitCost : Array[int] = [10,20,50,100]
var purchaseGrapefruitMultiplier : Array[float] = [1.1,1.2,1.05,0]
## The Limit of how many times you can buy an upgrade
var purchaseAmountLimit : Array[int] = [10,9,20,1]
enum upgradeNames {PopperCooldownDecrease,HammerCooldownDecrease,MoreGoldens,NonSingleLaser}
## How many upgrades you currently have, all start at 0 at the beginning of the game.
var upgradeLevels : Array[int] = [0,0,0,0]

var ticksCountedForComboIndicator : int = 0
var totalOfTickPositions : Vector2 = Vector2.ZERO
var comboIndicator : PackedScene = load("res://objects/combo_indicator.tscn")
# Called when the node enters the scene tree for the first time.
func _ready():
	if(DebugModeHandler.enableDebug):
		_debugSetup()
	
	challengeTimer.wait_time = randf_range(min_challenge_delay,max_challenge_delay)
	print(challengeTimer.wait_time)
	challengeTimer.start()
	print("purchaseGrapefruitCost: " + str(purchaseGrapefruitCost))
	process_round_data(roundChain.rounds[0])

func _gameOver():
	gameOver = true
	if DebugModeHandler.enableDebug: return
	if(SaveManager.scores[0] < ticksPopped):
		SaveManager._save_score(0,ticksPopped)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	var combo : ComboLevelIndicator = comboIndicator.instantiate()
	get_tree().root.add_child.call_deferred(combo)
	combo.comboLevel = ticksCountedForComboIndicator
	combo.global_position = totalOfTickPositions / ticksCountedForComboIndicator
	ticksCountedForComboIndicator = 0
	totalOfTickPositions = Vector2.ZERO
	
	if DebugModeHandler.enableDebug:
		_debugProcess()
	
	if(Input.is_action_just_pressed("Pause")):
		if Game_Paused:
			unpause()
		else:
			pause()


	if(Game_Paused || gameOver):
		Input.set_custom_mouse_cursor(BigCursor)
	
	
	if(HealthBar != null):
		HealthBar.health = health
		if health < 0:
			_gameOver()
		if(LoseTitle != null):
			LoseTitle.visible = gameOver
	
	if(lemon_meter != null):
		#if(lemonPower < 0): lemonPower = 0
		#
		#if(lemonPower < 5 && lemons < 3): lemon_meter.modulate.a = 0.5
		#else: lemon_meter.modulate.a = 1
		#
		#
		##lemon_meter.juice = clampi(lemonPower,0,lemon_meter.max_juice)
		if(lemonPower > lemon_meter.max_juice):
			_increase_lemons(floori(lemonPower as float / lemon_meter.max_juice as float))
			lemonPower = lemonPower % (lemon_meter.max_juice)
			lemon_meter.juice = lemonPower
		LemonCounter.text = str(lemons)
	challengeProcess(_delta)
	if _get_alive_ticks() <= 0 and yearnsForTheShop and not inShop:
		_enterShop()

func pause():
	Game_Paused = true
	get_tree().paused = Game_Paused
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	lastMousePositionOnPause = get_window().get_mouse_position()

func unpause():
	Game_Paused = false
	get_tree().paused = Game_Paused
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Input.set_custom_mouse_cursor(SmallCursor, Input.CURSOR_ARROW, Vector2(0.5,0.5) )
	get_window().warp_mouse(lastMousePositionOnPause)

func process_round_data(round_to_process : RoundData):
	ticksCountedForRoundAdvance = 0
	ticksUntilNextRound = round_to_process.ticks_to_pop_until_next_round
	print(round_to_process.check_if_should_set_weights())
	if round_to_process.check_if_should_set_weights():
		normalWeight = round_to_process.normal_weight
		teleportWeight = round_to_process.teleport_weight
		armoredWeight = round_to_process.armored_weight
		massiveWeight = round_to_process.massive_weight
		splitterWeight = round_to_process.splitter_weight
		speedWeight = round_to_process.speed_weight
	
	if round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.ADVANCES_OR_STAYS:
		music.advance_or_stay()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.RESET:
		music.resolve()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.ADVANCES_OR_RESETS:
		music.advance_or_reset()
	elif round_to_process.musicChange == RoundData.MUSIC_CHANGE_TYPE.STAYS:
		pass
	if round_to_process.set_ticks_per_spawn_cycle_instead_of_modify:
		ticksPerSpawnCycle = round_to_process.ticks_per_spawn_cycle_modifier
	else:
		ticksPerSpawnCycle += round_to_process.ticks_per_spawn_cycle_modifier
	
	if round_to_process.set_seconds_between_spawn_cycles_instead_of_modify:
		spawnTimer.wait_time = round_to_process.seconds_between_spawn_cycles_modifier
	else:
		spawnTimer.wait_time += round_to_process.seconds_between_spawn_cycles_modifier
	
	if round_to_process.summonsShop:
		_wantShop()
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
	
	if ticksCountedForRoundAdvance >= ticksUntilNextRound and currentRound < roundChain.rounds.size()-1:
		currentRound += 1
		process_round_data(roundChain.rounds[currentRound])
	
	#match ticksCountedForRoundAdvance:
		#15:
			#currentRound += 1
			#music.SetLevel(1)
			#ticksPerSpawnCycle = 2
			#spawnTimer.wait_time = 1.25
		#30:
			#currentRound += 1
			#music.SetLevel(2)
			#teleportWeight = 1
		#50:
			#currentRound += 1
			#music.SetLevel(3)
			#armoredWeight = 1
		#100:
			#currentRound += 1
			#music.SetLevel(4)
			#massiveWeight = 1
			#armoredWeight = 4
			#teleportWeight = 4
			#normalWeight = 10
		#175:
			#currentRound += 1
			#music.SetLevel(5)
			#massiveWeight = 2
			#armoredWeight = 5
			#teleportWeight = 5
			#normalWeight = 6
		#250:
			#currentRound += 1
			#music.resolve()
			#_wantShop()
			#spawnTimer.wait_time = 3
			#massiveWeight = 0
			#armoredWeight = 0
			#teleportWeight = 0
			#normalWeight = 3
			#splitterWeight = 1
		#300:
			#currentRound += 1
			#music.SetLevel(1)
			#spawnTimer.wait_time = 1.5
			#massiveWeight = 0
			#armoredWeight = 1
			#teleportWeight = 1
			#normalWeight = 3
			#splitterWeight = 3
		#360:
			#currentRound += 1
			#music.SetLevel(2)
			#massiveWeight = 2
			#armoredWeight = 9
			#teleportWeight = 9
			#normalWeight = 27
			#splitterWeight = 27
		#450:
			#currentRound += 1
			#music.SetLevel(3)
			#massiveWeight = 2
			#armoredWeight = 3
			#teleportWeight = 3
			#normalWeight = 2
			#splitterWeight = 4
		#520:
			#currentRound += 1
			#music.SetLevel(4)
			#massiveWeight = 3
			#armoredWeight = 4
			#teleportWeight = 4
			#normalWeight = 1
			#splitterWeight = 5
			##goldenWeight = 0.2
		#750:
			#currentRound += 1
			#music.SetLevel(5)
			#ticksPerSpawnCycle = 3
			#spawnTimer.wait_time = 1.1
			#massiveWeight = 4
			#armoredWeight = 4
			#teleportWeight = 4
			#normalWeight = 1
			#splitterWeight = 6
			##goldenWeight = 0.2
		#1000:
			#currentRound += 1
			#_wantShop()
		#1750:
			#currentRound += 1
			#_wantShop()
		#2750:
			#currentRound += 1 
			#_wantShop()

func _increase_lemon_juice(amount : int):
	if amount < 0: 
		lemonPower += amount
		if lemonPower < 0:
			lemonPower = 0
		lemon_meter.juice = lemonPower
		return
	var amountToIncrease = amount
	$LemonJuiceSounder.increase_lemon_juice(lemonPower,amountToIncrease)
	lemonPower += amountToIncrease
	lemon_meter.juice = lemonPower

func _increase_lemons(amount : int,fromShop : bool = false):
	if amount < 0:
		if (not inShop) or fromShop: 
			lemons += amount
		if lemons < 0:
			lemons = 0
		return
	#var sfx : AudioStreamPlayer = LemonSounder.instantiate()
	#add_child.call_deferred(sfx)
	#sfx.amount = amount
	#LemonSounder.onPlayed.connect(_on_lemon_sounder_started_sound)
	var amountProcess = amount
	if inChallenge:
		amountProcess *= 2
	grapefruits += amountProcess
	$LemonSounder._add_lemons(amountProcess)

func decrease_grapefruits(amount : int):
	grapefruits = max(0,grapefruits - amount)
func _on_lemon_sounder_started_sound():
	lemons += 1

func _onHurtPlayer(dealDamage : int):
	#check invincible cheat
	if DebugModeHandler.invincible && DebugModeHandler.enableDebug: return
	#decrease damage and play hurt sound
	health -= 1
	HealthBar.on_hurt()

func _spawnTick(spawnPosition : Vector2 = Vector2.INF, exclude = Array()):
	if(Game_Paused or inShop or yearnsForTheShop): return
	
	var tickWeights : PackedFloat32Array = PackedFloat32Array([
	normalWeight,teleportWeight,armoredWeight,massiveWeight,splitterWeight,speedTick
	])
	var ticks : Array[PackedScene] = [
	normalTick  ,teleportTick  ,armoredTick  ,massiveTick  , splitterTick , speedTick
	]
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
	
	if(exclude.size() > 0):
		var exclusionIDs : Array[int]
		var id : int = 0
		for tickEntry in ticks.duplicate():
			if exclude.has(tickEntry):
				exclusionIDs.append(id)
			id += 1
		exclusionIDs.reverse()
		for exclusionID in exclusionIDs:
			ticks.remove_at(exclusionID)
			tickWeights.remove_at(exclusionID)
	
	var amountOfTicks = ticksPerSpawnCycle
	if challengeEffect == CHALLENGE_EFFECTS.TELEPORT_ONLY:
		amountOfTicks += 2
	
	for i in round(randf_range(1,amountOfTicks)):
		
		#var chosenTick = tickOptions.pick_random()
		var chosenTick = ticks[rng.rand_weighted(tickWeights)]
		#Challenge Overrides
		if challengeEffect == CHALLENGE_EFFECTS.TELEPORT_ONLY:
			chosenTick = teleportTick
		#Upgrade Stuff
		var goldenWeightProcess = goldenWeight + (upgradeLevels[upgradeNames.MoreGoldens] * 0.05) 
		if(randf_range(0,100) < goldenWeightProcess ): chosenTick = goldenTick
		
		var spawnedTick = chosenTick.instantiate()
		tickSpawnDirectory.add_child.call_deferred(spawnedTick)
		
		#I moved this to tick code but hopefully it gets overriden for giant ticks spawning thhem.
		if spawnPosition != Vector2.INF:
			spawnedTick.position = spawnPosition
			spawnedTick.oldPosition = spawnPosition
		spawnedTick.roundID = currentRound
	
	
func _golden_tick_dead():
	var availableActions = range(5)
	
	if weaponButtonContainer.get_node("FusionGunButton").isDisabled == false: 
		availableActions.erase(1) 
	if weaponButtonContainer.get_node("LaserCannonButton").isDisabled == false:
		availableActions.erase(2) 
	if weaponButtonContainer.get_node("AeroNeedleButton").isDisabled == false:
		availableActions.erase(3) 
	if health < HealthBar.maxHealth:
		availableActions.erase(4)
	
	var action = availableActions.pick_random()
	if action == 0: _increase_lemons(10)
	if action == 1: weaponButtonContainer.get_node("FusionGunButton").isDisabled = false 
	if action == 2: weaponButtonContainer.get_node("LaserCannonButton").isDisabled = false 
	if action == 3: weaponButtonContainer.get_node("AeroNeedleButton").isDisabled = false 
	if action == 4: health += 1
	
	$GoldenTickSound.play()
func _debugSetup():
	if DebugModeHandler.infiniteLemons:
		lemons = 9999999999
	if DebugModeHandler.ChangeTickWeights:
		print("debug changing weights")
		var dbWeights = DebugModeHandler.tickWeights
		var ids := DebugModeHandler.tickID
		normalWeight = dbWeights[ids.normal]
		teleportWeight = dbWeights[ids.teleport]
		armoredWeight = dbWeights[ids.armored]
		massiveWeight = dbWeights[ids.giant]
		splitterWeight = dbWeights[ids.splitter]
		goldenWeight = dbWeights[ids.golden]
		splitterWeight = dbWeights[ids.splitter]
	if DebugModeHandler.changeSpawnTime:
		spawnTimer.wait_time = DebugModeHandler.tickSpawnTime
		spawnTimer.start()
	for i in range(DebugModeHandler.poppedTicks):
		_onTickPopped(-1,0,0,Vector2.ZERO)
	if DebugModeHandler.TenSecondChallengeDelay:
		min_challenge_delay = 10
		max_challenge_delay = 10
	_increase_lemons(DebugModeHandler.lemonsStartOutWith)
	
func _debugProcess():
	if DebugModeHandler.infiniteLemons:
		lemons = 9999999999
	if DebugModeHandler.changeSpawnTime:
		spawnTimer.wait_time = DebugModeHandler.tickSpawnTime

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

func _endEventDecorations():
	music.EndBattleSong()
	var DisplayPlayer : AnimationPlayer = ChallengeDisplay.get_node("AnimationPlayer")
	DisplayPlayer.play_backwards(DisplayPlayer.autoplay)


func _on_challenge_timer_timeout() -> void:
	if inChallenge:
		end_challenge()
		return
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
	var shop = ShopObject.instantiate()
	ShopSpawnLocation.add_child(shop)
	inShop = true
	

func purchase(purchaseType : int) -> bool:
	if grapefruits < purchaseGrapefruitCost[purchaseType]: return false
	if upgradeLevels[purchaseType] >= purchaseAmountLimit[purchaseType]: return false
	decrease_grapefruits(purchaseGrapefruitCost[purchaseType])
	purchaseGrapefruitCost[purchaseType] = roundi(purchaseGrapefruitCost[purchaseType] *  purchaseGrapefruitMultiplier[purchaseType])
	upgradeLevels[purchaseType] += 1
	return true

func _onShopLeave():
	challengeTimer.paused = false
	inShop = false
	yearnsForTheShop = false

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
