extends Tick
@export var armoredSprite : SpriteFrames
@export var unArmoredSprite : SpriteFrames

var armor = 1
func _process(delta):
	$HelmetParticle.process_material.scale_max = scale.x
	$HelmetParticle.process_material.scale_min = scale.x
	
	$BreakParticles.process_material.scale_max = scale.x
	$BreakParticles.process_material.scale_min = scale.x

	
	print($BreakParticles.process_material.scale_max)
	super._process(delta)

func _onPop():
	if(armor == 0):
		super._onPop()
		return
	
	armor -= 1
	
	if(armor == 0):
		$AnimatedSprite2D.sprite_frames = unArmoredSprite
		$BreakParticles.emitting = true
		$HelmetParticle.emitting = true
