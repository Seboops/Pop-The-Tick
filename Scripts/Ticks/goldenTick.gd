extends Tick
@export var disappearSFX : AudioStream
@onready var sfx : SFX_Spawner = get_tree().current_scene.get_node("MainSoundSpawner")

func post_ready():
	stainTexture = load("res://Sprites/Ticks/StainGolden.png")

func die(_lemonJuiceIncrease = 1, _lemonsIncrease = 0):
	super.die(_lemonJuiceIncrease, _lemonsIncrease)
	GameManager._golden_tick_dead()
	$GPUParticles2D.queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func grow(delta):
	scale -= Vector2.ONE * delta * growSpeed
	if(scale.x <= 0.05):
		sfx.random_pitch_play(disappearSFX,1,1)
		queue_free()
