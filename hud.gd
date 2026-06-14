extends CanvasLayer

@onready var hearts = [
	$HealthBar/Heart1,
	$HealthBar/Heart2,
	$HealthBar/Heart3
]
@onready var game_over_screen = $GameOverScreen
@onready var exhibit_label = $ExhibitLabel

func _ready():
	game_over_screen.visible = false
	game_over_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$GameOverScreen/Background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$GameOverScreen/GameOverLabel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_on_health_changed(3)
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
		player.game_over.connect(_on_game_over)
	var main = get_tree().get_first_node_in_group("main")
	if main:
		_on_exhibit_delivered(0, main.total_exhibits)
		main.exhibit_delivered.connect(_on_exhibit_delivered)
		main.game_clear.connect(_on_game_clear)

func _on_health_changed(new_health: int):
	for i in range(hearts.size()):
		if i < new_health:
			hearts[i].color = Color(1, 0.1, 0.1, 1)
		else:
			hearts[i].color = Color(0.3, 0.3, 0.3, 1)

func _on_exhibit_delivered(count: int, total: int):
	exhibit_label.text = "전시물: " + str(count) + " / " + str(total)

func _on_game_over():
	game_over_screen.visible = true
	get_tree().paused = true

func _on_game_clear():
	game_over_screen.visible = true
	$GameOverScreen/GameOverLabel.text = "CLEAR!"
	$GameOverScreen/GameOverLabel.modulate = Color(0.2, 1, 0.2, 1)
	get_tree().paused = true
