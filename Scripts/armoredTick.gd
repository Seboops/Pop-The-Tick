extends Tick
@export var armoredSprite : SpriteFrames
@export var unArmoredSprite : SpriteFrames

var armor = 1

func _onPop():
	if(armor == 0):
		super._onPop()
		return
	
	armor -= 1
	
	if(armor == 0):
		$AnimatedSprite2D.sprite_frames = unArmoredSprite
		$BreakParticles.emitting = true
		$HelmetParticle.emitting = true
