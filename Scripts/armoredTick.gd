extends Tick
@export var unArmoredSprite : SpriteFrames

func _onPop():
	super._onPop()
	if(health == 1):
		$HelmetParticle.process_material.scale_max = scale.x
		$HelmetParticle.process_material.scale_min = scale.x
	
		$BreakParticles.process_material.scale_max = scale.x
		$BreakParticles.process_material.scale_min = scale.x
		
		$AnimatedSprite2D.sprite_frames = unArmoredSprite
		$BreakParticles.emitting = true
		$HelmetParticle.emitting = true
