extends CharacterBody2D

const SPEED = 150.0
const WANDER_SPEED = 50.0
const LIGHT_DETECT_RADIUS = 200.0
const SOUND_DETECT_RADIUS = 80.0
const SOUND_DETECT_RADIUS_SNEAK = 20.0
const ATTACK_RANGE = 70.0
const ATTACK_COOLDOWN = 1.5
const WANDER_CHANGE_TIME = 2.0

var player = null
var is_alerted = false
var is_attacking = false
var wander_dir = Vector2.ZERO
var wander_timer = 0.0

@onready var anim = $AnimatedSprite2D
@onready var alert_label = $AlertLabel

func _ready():
	player = get_tree().get_first_node_in_group("player")
	anim.play("walk_down")
	_pick_wander_dir()

func _physics_process(delta):
	if player == null:
		return
	var distance = global_position.distance_to(player.global_position)
	var detected = false
	if player.is_flashlight_on and distance < LIGHT_DETECT_RADIUS:
		detected = true
	var sound_radius = SOUND_DETECT_RADIUS_SNEAK if Input.is_action_pressed("sneak") else SOUND_DETECT_RADIUS
	if player.state != player.State.CARRYING and distance < sound_radius:
		detected = true
	is_alerted = detected
	alert_label.visible = is_alerted
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_animation()
		return
	if is_alerted:
		if distance <= ATTACK_RANGE:
			_attack()
		else:
			var chase_dir = (player.global_position - global_position).normalized()
			velocity = chase_dir * SPEED
	else:
		wander_timer -= delta
		if wander_timer <= 0.0:
			_pick_wander_dir()
		velocity = wander_dir * WANDER_SPEED
	move_and_slide()
	_update_animation()

func _pick_wander_dir():
	wander_timer = WANDER_CHANGE_TIME
	var angle = randf() * TAU
	wander_dir = Vector2(cos(angle), sin(angle))

func _attack():
	if is_attacking:
		return
	is_attacking = true
	player.take_damage(1)
	velocity = Vector2.ZERO
	await get_tree().create_timer(ATTACK_COOLDOWN).timeout
	is_attacking = false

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
