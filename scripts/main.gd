extends Node2D

@export var mob_scene: PackedScene
var score: int = 0

func _ready():
	$Player.hit.connect(game_over)
	$HUD.start_game.connect(_on_HUD_start_game)

func game_over() -> void:
	# Detener INMEDIATAMENTE los timers
	$ScoreTimer.stop()
	$MobTimer.stop()
	
	# Matar al jugador
	if $Player.has_method("die"):
		$Player.die()
	
	# Congelar el score actual (no más incrementos)
	# El score ya está guardado y no cambiará
	
	# Mostrar Game Over
	await $HUD.show_game_over()

func new_game() -> void:
	# Limpiar mobs anteriores
	get_tree().call_group("mobs", "queue_free")

	# Reiniciar score a 0
	score = 0
	$HUD.update_score(score)

	# Reiniciar jugador
	$Player.start($StartPosition.position)
	
	# Mostrar mensaje
	await $HUD.show_message("Get Ready")
	
	# Iniciar el juego
	$StartTimer.start()

func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	mob.add_to_group("mobs")

	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	mob.position = mob_spawn_location.position
	var direction = mob_spawn_location.rotation + PI / 2.0
	direction += randf_range(-PI / 4.0, PI / 4.0)
	mob.rotation = direction

	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)

func _on_score_timer_timeout() -> void:
	# Solo incrementar si el timer está activo
	if $ScoreTimer.is_stopped():
		return
		
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func _on_HUD_start_game() -> void:
	new_game()
