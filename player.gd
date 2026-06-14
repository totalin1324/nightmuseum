extends CharacterBody2D

const NORMAL_SPEED = 180.0
const SNEAK_SPEED = 100.0
const CARRY_SPEED = 130.0

const MAX_HEALTH = 3
var health = MAX_HEALTH
var is_invincible = false

@onready var flashlight = $PointLight2D
@onready var anim = $AnimatedSprite2D

enum State { NORMAL, SNEAKING, CARRYING }
var state = State.NORMAL
var is_flashlight_on = true
var carried_exhibit = null
var nearby_exhibit = null

signal game_over
signal health_changed(new_health)

func _ready():
	flashlight.visible = true
	anim.play("walk_down")

func _physics_process(delta):
	var direction = Vector2.ZERO
	if Input.is_action_pressed("move_up"):
		direction.y -= 1
	if Input.is_action_pressed("move_down"):
		direction.y += 1
	if Input.is_action_pressed("move_left"):
		direction.x -= 1
	if Input.is_action_pressed("move_right"):
		direction.x += 1
	if direction != Vector2.ZERO:
		direction = direction.normalized()
	var speed = NORMAL_SPEED
	if state == State.CARRYING:
		speed = CARRY_SPEED
	elif Input.is_action_pressed("sneak"):
		speed = SNEAK_SPEED
	velocity = direction * speed
	move_and_slide()
	_update_animation(direction)
	if state == State.CARRYING and carried_exhibit != null:
		carried_exhibit.global_position = global_position + Vector2(0, -30)

func _update_animation(direction: Vector2):
	var prefix = "walk"
	if state == State.CARRYING:
		prefix = "carry"
	elif not is_flashlight_on:
		prefix = "flashlight_off"
	if direction == Vector2.ZERO:
		anim.stop()
		return
	if direction.x > 0:
		anim.flip_h = false
	elif direction.x < 0:
		anim.flip_h = true
	if abs(direction.x) > abs(direction.y):
		anim.play(prefix + "_right")
	elif direction.y < 0:
		anim.play(prefix + "_up")
	else:
		anim.play(prefix + "_down")

func _input(event):
	if Input.is_action_just_pressed("flashlight"):
		if state != State.CARRYING:
			is_flashlight_on = not is_flashlight_on
			flashlight.visible = is_flashlight_on
	if Input.is_action_just_pressed("interact"):
		if state == State.NORMAL and nearby_exhibit != null:
			carried_exhibit = nearby_exhibit
			carried_exhibit.pick_up()
			state = State.CARRYING
			is_flashlight_on = false
			flashlight.visible = false
		elif state == State.CARRYING and carried_exhibit != null:
			carried_exhibit.drop(global_position + Vector2(40, 0))
			carried_exhibit = null
			state = State.NORMAL

func take_damage(amount: int):
	if is_invincible:
		return
	health -= amount
	emit_signal("health_changed", health)
	if health <= 0:
		emit_signal("game_over")
		return
	is_invincible = true
	_blink()
	await get_tree().create_timer(1.5).timeout
	is_invincible = false
	anim.modulate = Color(1, 1, 1, 1)

func _blink():
	for i in range(6):
		anim.modulate = Color(1, 0.3, 0.3, 0.5)
		await get_tree().create_timer(0.13).timeout
		anim.modulate = Color(1, 1, 1, 1)
		await get_tree().create_timer(0.12).timeout

func _on_exhibit_entered(body):
	if body.has_method("pick_up"):
		nearby_exhibit = body

func _on_exhibit_exited(body):
	if body == nearby_exhibit:
		nearby_exhibit = null
