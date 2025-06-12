class_name GameManagerClass
extends Node
var ticksPopped = 0
var Game_Paused = false

@export var music : EvolvingMusic


@export var normalTick : PackedScene
@export var teleportTick : PackedScene
@export var armoredTick : PackedScene
@export var massiveTick : PackedScene
@export var goldenTick : PackedScene
@export var splitterTick : PackedScene

#Tick SpawningVariables
var ticksPerSpawnCycle = 1
#Probability weights for each tick
var normalWeight = 3
var teleportWeight = 0
var armoredWeight = 0
var massiveWeight = 0
var splitterWeight = 0

var goldenWeight = 0.5

@export var HealthBar : Sprite2D
@export var LoseTitle : Control
@export var BigCursor : Texture2D
@export var SmallCursor : Texture2D
var damage = 0
var gameOver = false

var lemonPower = 5
var lemons = 0
@export var LemonMeter : Sprite2D
@export var LemonCounter : Label
@export var LemonSounder : PackedScene

@export var popper : PackedScene
@export var weaponButtonContainer : Control

@export var splatDir : Node2D

@export var challengeImages : Control

@onready var ChallengeAlert : Control = %ChallengeAlert
@onready var ChallengeDisplay : Control = %ChallengeDisplay
# Called when the node enters the scene tree for the first time.
func _ready():
	if(DebugModeHandler.enableDebug):
		_debugSetup()

func _gameOver():
	gameOver = true
	if DebugModeHandler.enableDebug: return
	if(SaveManager.scores[0] < ticksPopped):
		SaveManager._save_score(0,ticksPopped)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if DebugModeHandler.enableDebug:
		_debugProcess()
	
	if(Input.is_action_just_pressed("Pause")):
		Game_Paused = !Game_Paused
		get_tree().paused = Game_Paused
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		if(!Game_Paused): Input.set_custom_mouse_cursor(SmallCursor, Input.CURSOR_ARROW, Vector2(0.5,0.5) )
	
	if(Game_Paused || gameOver):
		Input.set_custom_mouse_cursor(BigCursor)
	
	
	if(HealthBar != null):
		HealthBar.frame = clampi(damage,0,HealthBar.hframes -1)
		if damage >= HealthBar.hframes:
			_gameOver()
		if(LoseTitle != null):
			LoseTitle.visible = gameOver
	
	if(LemonMeter != null):
		if(lemonPower < 0): lemonPower = 0
		
		if(lemonPower < 5 && lemons < 3): LemonMeter.modulate.a = 0.5
		else: LemonMeter.modulate.a = 1
		
		
		LemonMeter.frame = clampi(lemonPower,0,LemonMeter.hframes -1)
		if(lemonPower > LemonMeter.hframes - 1):
			_increase_lemons(1)
			lemonPower -= LemonMeter.hframes
		LemonCounter.text = str(lemons)
	
	

func _onTickPopped():
	if DebugModeHandler.enableDebug && DebugModeHandler.DisableDifficultyChanges: return
	
	if gameOver: return
	
	print("you Popped the Tick!")
	ticksPopped += 1
	match ticksPopped:
		15:
			music.SetLevel(1)
			ticksPerSpawnCycle = 2
			$Timer.wait_time = 1.25
			_startEventDecorations()
		30:
			music.SetLevel(2)
			teleportWeight = 1
			_endEventDecorations()
		50:
			music.SetLevel(3)
			armoredWeight = 1
		100:
			music.SetLevel(4)
			massiveWeight = 1
			armoredWeight = 4
			teleportWeight = 4
			normalWeight = 10
		175:
			music.SetLevel(5)
			massiveWeight = 2
			armoredWeight = 5
			teleportWeight = 5
			normalWeight = 6
		250:
			music.resolve()
			$Timer.wait_time = 3
			massiveWeight = 0
			armoredWeight = 0
			teleportWeight = 0
			normalWeight = 3
			splitterWeight = 1
		380:
			music.SetLevel(1)
			$Timer.wait_time = 1.5
			massiveWeight = 0
			armoredWeight = 1
			teleportWeight = 1
			normalWeight = 3
			splitterWeight = 3
		410:
			music.SetLevel(2)
			massiveWeight = 2
			armoredWeight = 9
			teleportWeight = 9
			normalWeight = 27
			splitterWeight = 27
		500:
			music.SetLevel(3)
			massiveWeight = 2
			armoredWeight = 3
			teleportWeight = 3
			normalWeight = 2
			splitterWeight = 4
		600:
			music.SetLevel(4)
			massiveWeight = 3
			armoredWeight = 4
			teleportWeight = 4
			normalWeight = 1
			splitterWeight = 5
			goldenWeight = 0.2
		850:
			music.SetLevel(5)
			ticksPerSpawnCycle = 3
			$Timer.wait_time = 1.1
			massiveWeight = 4
			armoredWeight = 4
			teleportWeight = 4
			normalWeight = 1
			splitterWeight = 6
			goldenWeight = 0.2

func _increase_lemons(amount : int):
	if amount < 0: 
		lemons += amount
		return
	#var sfx : AudioStreamPlayer = LemonSounder.instantiate()
	#add_child.call_deferred(sfx)
	#sfx.amount = amount
	#LemonSounder.onPlayed.connect(_on_lemon_sounder_started_sound)
	$LemonSounder._add_lemons(amount)
func _on_lemon_sounder_started_sound():
	lemons += 1

func _onHurtPlayer(dealDamage : int):
	#check invincible cheat
	if DebugModeHandler.invincible && DebugModeHandler.enableDebug: return
	#decrease damage and play hurt sound
	damage += dealDamage
	HealthBar.get_node("HurtSound").play()

func _spawnTick(spawnPosition = Vector2(randf_range(-100,100),randf_range(-100,100)), exclude = Array()):
	if(Game_Paused): return
	
	var tickOptions : Array[PackedScene]
	for i in normalWeight:
		tickOptions.append(normalTick)
	for i in teleportWeight:
		tickOptions.append(teleportTick)
	for i in armoredWeight:
		tickOptions.append(armoredTick)
	for i in massiveWeight:
		tickOptions.append(massiveTick)
	for i in splitterWeight:
		tickOptions.append(splitterTick)
	if(tickOptions.size() <= 0): return
	
	if(exclude.size() > 0):
		tickOptions = tickOptions.filter(func(n): return !exclude.has(n))
	
	for i in round(randf_range(1,ticksPerSpawnCycle)):
		
		var chosenTick = tickOptions.pick_random()
		
		if(randf_range(0,100) < goldenWeight ): chosenTick = goldenTick
		
		var spawnedTick = chosenTick.instantiate()
		get_tree().current_scene.add_child.call_deferred(spawnedTick)
		
		#remove this and program this into the tick code
		spawnedTick.position = spawnPosition
		spawnedTick.oldPosition = spawnPosition
	
	
func _golden_tick_dead():
	var availableActions = range(5)
	
	if weaponButtonContainer.get_node("FusionGunButton").isDisabled == false: 
		availableActions.erase(1) 
	if weaponButtonContainer.get_node("LaserCannonButton").isDisabled == false:
		availableActions.erase(2) 
	if weaponButtonContainer.get_node("AeroNeedleButton").isDisabled == false:
		availableActions.erase(3) 
	if damage <= 0:
		availableActions.erase(4)
	
	var action = availableActions.pick_random()
	if action == 0: _increase_lemons(10)
	if action == 1: weaponButtonContainer.get_node("FusionGunButton").isDisabled = false 
	if action == 2: weaponButtonContainer.get_node("LaserCannonButton").isDisabled = false 
	if action == 3: weaponButtonContainer.get_node("AeroNeedleButton").isDisabled = false 
	if action == 4: damage -= 1
	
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
	if DebugModeHandler.changeSpawnTime:
		$Timer.wait_time = DebugModeHandler.tickSpawnTime
		$Timer.start()
	for i in range(DebugModeHandler.poppedTicks):
		_onTickPopped()
	lemons = DebugModeHandler.lemonsStartOutWith
	
func _debugProcess():
	if DebugModeHandler.infiniteLemons:
		lemons = 9999999999
	if DebugModeHandler.changeSpawnTime:
		$Timer.wait_time = DebugModeHandler.tickSpawnTime
		

func _startEventDecorations():
	music.StartBattleSong()
	ChallengeAlert.visible = true
	ChallengeDisplay.visible = true
	var AlertPlayer : AnimationPlayer = ChallengeAlert.get_node("AnimationPlayer")
	AlertPlayer.play("pop_in")
	var DisplayPlayer : AnimationPlayer = ChallengeAlert.get_node("AnimationPlayer")
	DisplayPlayer.play(DisplayPlayer.autoplay)
	DisplayPlayer.animation_set_next(DisplayPlayer.autoplay,"inbetween")

func _endEventDecorations():
	music.EndBattleSong()
	var DisplayPlayer : AnimationPlayer = ChallengeAlert.get_node("AnimationPlayer")
	DisplayPlayer.play_backwards(DisplayPlayer.autoplay)
