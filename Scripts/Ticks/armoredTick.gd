extends Tick
@export var unArmoredSprite : SpriteFrames

func _checkDamage(lemonPowerIncrease = 1, lemonsIncrease = 0):
	if(health <= 1 and not dead):
		$HelmetParticle.process_material.scale_max = scale.x/5
		$HelmetParticle.process_material.scale_min = scale.x/5
	
		$BreakParticles.process_material.scale_max = scale.x/5
		$BreakParticles.process_material.scale_min = scale.x/5
		
		tick_animated_sprite.sprite_frames = unArmoredSprite
		tick_animated_sprite.play("default")
		$BreakParticles.emitting = true
		$HelmetParticle.emitting = true
	super._checkDamage(lemonPowerIncrease,lemonsIncrease)
