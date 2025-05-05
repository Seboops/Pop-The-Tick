extends Tick
@export var unArmoredSprite : SpriteFrames

func _checkDamage(lemonPowerIncrease = 1, lemonsIncrease = 0):
	super._checkDamage(lemonPowerIncrease,lemonsIncrease)
	if(health <= 1):
		$HelmetParticle.process_material.scale_max = scale.x
		$HelmetParticle.process_material.scale_min = scale.x
	
		$BreakParticles.process_material.scale_max = scale.x
		$BreakParticles.process_material.scale_min = scale.x
		
		$AnimatedSprite2D.sprite_frames = unArmoredSprite
		$BreakParticles.emitting = true
		$HelmetParticle.emitting = true
