extends CharacterBody2D

@export var speed := 120.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var last_dir := "down"


func _ready():
	# Zapętlanie wszystkich animacji
	for a in ["walk_down", "walk_left", "walk_right", "walk_up"]:
		print(a, " loop: ", anim.sprite_frames.get_animation_loop(a))
		anim.sprite_frames.set_animation_loop(a, true)


func _physics_process(_delta):
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()

	if dir != Vector2.ZERO:
		# Kierunek animacji
		if abs(dir.x) > abs(dir.y):
			last_dir = "right" if dir.x > 0 else "left"
		else:
			last_dir = "down" if dir.y > 0 else "up"
		anim.play("walk_" + last_dir)
	else:
		# Stanie: środkowa klatka w ostatnim kierunku
		anim.animation = "walk_" + last_dir
		anim.stop()
		anim.frame = 1
