extends Area2D

signal exhibit_delivered

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not "state" in body:
		return
	if body.state == body.State.CARRYING and body.carried_exhibit != null:
		body.carried_exhibit.queue_free()
		body.carried_exhibit = null
		body.state = body.State.NORMAL
		emit_signal("exhibit_delivered")
