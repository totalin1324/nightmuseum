extends Node2D

var delivered_count = 0
var total_exhibits = 4

signal exhibit_delivered(count, total)
signal game_clear

func _ready():
	_create_walls()
	var pool = [
		Vector2(300, -600),
		Vector2(700, -600),
		Vector2(950, -300),
		Vector2(-1000, 450),
		Vector2(-600, 650),
		Vector2(-1100, 750),
		Vector2(300, 350),
		Vector2(750, 500),
		Vector2(1000, 700),
	]
	pool.shuffle()
	_spawn_exhibits(pool.slice(0, 3))
	_spawn_enemies(pool.slice(3, 6))

func _on_exhibit_delivered() -> void:
	delivered_count += 1
	emit_signal("exhibit_delivered", delivered_count, total_exhibits)
	if delivered_count >= total_exhibits:
		emit_signal("game_clear")
		get_tree().paused = true

func _create_walls():
	var walls = [
		[-1280, -164, 305, 64],
		[-825, -164, 1350, 64],
		[675, -164, 557, 64],
		[-1280, 100, 505, 64],
		[-625, 100, 1250, 64],
		[775, 100, 457, 64],
		[-82, -864, 64, 700],
		[-82, 164, 64, 716],
	]
	for w in walls:
		var body = StaticBody2D.new()
		var shape = CollisionShape2D.new()
		var rect = RectangleShape2D.new()
		var visual = ColorRect.new()
		rect.size = Vector2(w[2], w[3])
		shape.shape = rect
		shape.position = Vector2(w[2] / 2.0, w[3] / 2.0)
		visual.size = Vector2(w[2], w[3])
		visual.color = Color(0.2, 0.18, 0.15, 1.0)
		body.add_child(shape)
		body.add_child(visual)
		body.position = Vector2(w[0], w[1])
		add_child(body)

func _spawn_exhibits(positions: Array):
	var exhibit_scene = preload("res://exhibit.tscn")
	for pos in positions:
		var exhibit = exhibit_scene.instantiate()
		exhibit.position = pos
		add_child(exhibit)

func _spawn_enemies(positions: Array):
	var enemy_scene = preload("res://enemy.tscn")
	for pos in positions:
		var enemy = enemy_scene.instantiate()
		enemy.position = pos
		add_child(enemy)
