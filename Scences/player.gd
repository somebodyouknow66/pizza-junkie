extends CharacterBody2D


@export var speed := 350.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(_delta: float) -> void:
	# get_vector keeps diagonal speed the same as straight speed
	var dir := Input.get_vector("left", "right", "up", "down")
	velocity = dir * speed
	move_and_slide()

	if dir.x != 0.0:
		sprite.flip_h = dir.x < 0.0

	var wanted := "Run" if dir != Vector2.ZERO else "Idle"
	if sprite.animation != wanted:
		sprite.play(wanted)
