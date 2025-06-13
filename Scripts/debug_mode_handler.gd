extends Node

var enableDebug := false
var invincible = false
var lemonsStartOutWith := 0
var ticksPoppedLevel := 0
var poppedTicks := 0

var allWeaponsEnabled := false
var infiniteLemons := false
var ticksGrowFast := false
var DisableDifficultyChanges := false
var changeSpawnTime := false
var musicLevel := 1
var TenSecondChallengeDelay := false

var ChangeTickWeights := false
var tickWeights = [1,0,0,0,0,0.1]
enum tickID {normal,teleport,armored,giant,splitter,golden}
var tickSpawnTime = 5
