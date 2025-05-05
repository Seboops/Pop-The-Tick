extends Tick

func die(_lemonPowerIncrease = 1, _lemonsIncrease = 0):
	super.die(_lemonPowerIncrease, _lemonsIncrease)
	GameManager._golden_tick_dead()
	$GPUParticles2D.queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func grow(delta):
	scale -= Vector2.ONE * delta * growSpeed
	if(scale.x <= 0.05): queue_free()
