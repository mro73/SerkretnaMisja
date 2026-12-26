extends Node2D

@export var speed := 60.0              # wielokrotność 60 = płynny ruch
@export var pause_at_corners := 1.5    # ile sekund stoi i rozgląda się w rogu
@export var cone_length := 192.0       # zasięg wzroku (3 kafelki po 64 px)
@export var cone_width := 160.0        # szerokość stożka na końcu
@export var look_angle := 45.0         # o ile stopni rozgląda się na boki
@export var hearing_radius := 96.0     # słyszy ruszającą się Mankę w tym promieniu
@export var alert_time := 1.5          # ile sekund patrzy w stronę hałasu

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var cone: Area2D = $VisionCone
@onready var touch: Area2D = $Touch
@onready var follow: PathFollow2D = get_parent()

var rat: Node2D
var last_pos: Vector2
var dir_name := "down"
var pause_left := 0.0
var alert_left := 0.0
var caught := false

const ANGLES := {"right": 0.0, "down": 90.0, "left": 180.0, "up": -90.0}


func _ready():
	for a in ["walk_down", "walk_left", "walk_right", "walk_up"]:
		anim.sprite_frames.set_animation_loop(a, true)

	# Stożek widzenia: trójkąt skierowany w prawo, obracany kodem
	var pts := PackedVector2Array([
		Vector2(0, 0),
		Vector2(cone_length, -cone_width / 2),
		Vector2(cone_length, cone_width / 2)
	])
	$VisionCone/CollisionPolygon2D.polygon = pts
	$VisionCone/Polygon2D.polygon = pts
	$VisionCone/Polygon2D.color = Color(1.0, 0.95, 0.5, 0.25)

	rat = get_tree().get_first_node_in_group("player")
	last_pos = global_position


func _physics_process(delta):
	if caught:
		return

	# Słuch: ruszająca się Manka blisko Frici
	if alert_left <= 0.0 and _hears_rat():
		alert_left = alert_time
		_face(_dir_from(rat.global_position - global_position))

	if alert_left > 0.0:
		# Stoi i wpatruje się w miejsce, skąd usłyszała hałas
		alert_left -= delta
	elif pause_left > 0.0:
		# Stoi w rogu i rozgląda się na boki
		pause_left -= delta
		var t := 1.0 - pause_left / pause_at_corners
		cone.rotation_degrees = ANGLES[dir_name] + sin(t * TAU) * look_angle
	else:
		follow.progress += speed * delta
		var move := global_position - last_pos
		last_pos = global_position
		if move.length() > 0.01:
			var new_dir := _dir_from(move)
			if new_dir != dir_name:
				_face(new_dir)
				pause_left = pause_at_corners
			else:
				anim.play("walk_" + dir_name)

	_check_rat()


func _hears_rat() -> bool:
	if rat == null or rat.is_hidden:
		return false
	if rat.velocity.length() == 0.0:
		return false
	return global_position.distance_to(rat.global_position) < hearing_radius


func _face(d: String):
	dir_name = d
	cone.rotation_degrees = ANGLES[d]
	anim.animation = "walk_" + d
	anim.frame = 0
	anim.pause()


func _dir_from(v: Vector2) -> String:
	if abs(v.x) > abs(v.y):
		return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"


func _check_rat():
	for body in cone.get_overlapping_bodies():
		if body.is_in_group("player") and not body.is_hidden:
			_catch()
			return
	for body in touch.get_overlapping_bodies():
		if body.is_in_group("player"):
			_catch()
			return


func _catch():
	caught = true
	anim.pause()
	print("Frici złapała Mankę!")
	await get_tree().create_timer(0.8).timeout
	get_tree().reload_current_scene()
