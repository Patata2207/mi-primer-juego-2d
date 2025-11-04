extends Node2D

@export var mob_scene: PackedScene
var score: int = 0

func _ready():
	$Player.hit.connect(game_over)
	$HUD.start_game.connect(_on_HUD_start_game)

func game_over() -> void:

	$ScoreTimer.stop()
	$MobTimer.stop()
	$Music.stop()
	$DeathSound.play()
	

	if $Player.has_method("die"):
		$Player.die()
	

	
	
	await $HUD.show_game_over()

func new_game() -> void:

	get_tree().call_group("mobs", "queue_free")

	score = 0
	$HUD.update_score(score)


	$Player.start($StartPosition.position)
	

	await $HUD.show_message("Get Ready")
	

	$StartTimer.start()
	$Music.play()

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
	if $ScoreTimer.is_stopped():
		return
		
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func _on_HUD_start_game() -> void:
	new_game()
