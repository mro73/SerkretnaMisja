extends CharacterBody2D

@export var speed := 120.0
@export var tint := Color(1.12, 1.10, 1.05)   # lekko rozjaśniony kolor szczura

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var last_dir := "down"
var is_hidden := false   # kryjówki ustawią to później na true
var horizontal_last := true   # czy ostatnio wciśnięto lewo/prawo
var was_moving := false       # czy w poprzedniej klatce szczur chodził
var next_step := 0            # która klatka kroku przy ruszeniu (0 lub 2)


func _ready():
	# Zapętlanie wszystkich animacji
	for a in ["walk_down", "walk_left", "walk_right", "walk_up"]:
		anim.sprite_frames.set_animation_loop(a, true)
		anim.modulate = tint # Kolor szczurka


func _physics_process(_delta):
	var x := Input.get_axis("move_left", "move_right")
	var y := Input.get_axis("move_up", "move_down")

	# Która oś była wciśnięta ostatnio
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		horizontal_last = true
	if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
		horizontal_last = false

	# 4 kierunki: przy dwóch klawiszach wygrywa ostatnio wciśnięty
	var dir := Vector2(x, y)
	if x != 0 and y != 0:
		dir = Vector2(x, 0) if horizontal_last else Vector2(0, y)

	velocity = dir * speed
	move_and_slide()

	if dir != Vector2.ZERO:
		if dir.x != 0:
			last_dir = "right" if dir.x > 0 else "left"
		else:
			last_dir = "down" if dir.y > 0 else "up"
		anim.play("walk_" + last_dir)
		# Od razu krok przy ruchu
		if not was_moving:
			anim.frame = next_step
			next_step = 2 - next_step
		was_moving = true
	else:
		# Stanie: środkowa klatka w ostatnim kierunku
		anim.animation = "walk_" + last_dir
		anim.stop()
		anim.frame = 1
		was_moving = false
