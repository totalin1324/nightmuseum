extends CharacterBody2D

const SPEED = 90.0
const WANDER_SPEED = 40.0
const FLEE_RADIUS_LIGHT = 150.0
const FLEE_RADIUS_DARK = 60.0
const WANDER_CHANGE_TIME = 2.5

const MAP_LEFT = -1280.0
const MAP_RIGHT = 1232.0
const MAP_TOP = -864.0
const MAP_BOTTOM = 880.0
const MARGIN = 50.0

var player = null
var is_carried = false
var wander_dir = Vector2.ZERO
var wander_timer = 0.0

@onready var anim = $AnimatedSprite2D

func _ready():
	player = get_tree().get_first_node_in_group("player")
	anim.play("walk_down")
	_pick_wander_dir()

func _physics_process(delta):
	if is_carried or player == null:
		return

	var distance = global_position.distance_to(player.global_position)
	var flee_radius = FLEE_RADIUS_LIGHT if player.is_flashlight_on else FLEE_RADIUS_DARK

	if distance < flee_radius:
		var flee_dir = (global_position - player.global_position).normalized()
		velocity = flee_dir * SPEED
	else:
		wander_timer -= delta
		if wander_timer <= 0.0:
			_pick_wander_dir()
		velocity = wander_dir * WANDER_SPEED

	move_and_slide()
	_clamp_to_map()
	_update_animation()

func _pick_wander_dir():
	wander_timer = WANDER_CHANGE_TIME
	var angle = randf() * TAU
	wander_dir = Vector2(cos(angle), sin(angle))

func _clamp_to_map():
	var pos = global_position
	var clamped_x = clamp(pos.x, MAP_LEFT + MARGIN, MAP_RIGHT - MARGIN)
	var clamped_y = clamp(pos.y, MAP_TOP + MARGIN, MAP_BOTTOM - MARGIN)
	if clamped_x != pos.x:
		wander_dir.x = -wander_dir.x
	if clamped_y != pos.y:
		wander_dir.y = -wander_dir.y
	global_position = Vector2(clamped_x, clamped_y)

func _update_animation():
	if velocity == Vector2.ZERO:
		anim.stop()
		return
	if velocity.x > 0:
		anim.flip_h = false
		anim.play("walk_right")
	elif velocity.x < 0:
		anim.flip_h = true
		anim.play("walk_right")
	elif velocity.y < 0:
		anim.play("walk_up")
	else:
		anim.play("walk_down")

func pick_up():
	is_carried = true
	hide()

func drop(pos: Vector2):
	is_carried = false
	global_position = pos
	show()
