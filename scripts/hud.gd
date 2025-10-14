extends CanvasLayer

signal start_game

func show_message(text: String) -> void:
	$Message.text = text
	$Message.show()
	$MessageTimer.start()
	await $MessageTimer.timeout
	$Message.hide()

func show_game_over() -> void:
	# 1) Mostrar "Game Over" reutilizando el timer de show_message
	await show_message("Game Over")
	# 2) Mostrar el título un momento y luego enseñar el botón Start
	$Message.text = "Dodge the Creeps!"
	$Message.show()
	await get_tree().create_timer(1.0).timeout
	$StartButton.show()

func update_score(score: int) -> void:
	$ScoreLabel.text = str(score)

func _on_start_button_pressed() -> void:
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()
