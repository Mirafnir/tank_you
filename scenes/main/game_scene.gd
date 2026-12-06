extends Node2D

signal game_over(loser: int)

func _ready() -> void:
	$Map/Player1.player_id = 1
	$Map/Player2.player_id = 2
	$Map/Player1/Body.flip_h = true
	$Map/Player1/Turret.flip_h = true
	$Map/Player1.game_over.connect(display_end_game_screen)
	$Map/Player2.game_over.connect(display_end_game_screen)
	$Sounds/battle_theme.play()


func display_end_game_screen(loser_id: int) -> void:
	print(loser_id)
	await get_tree().create_timer(0.4).timeout
	$Map/Player1.set_process_mode(PROCESS_MODE_DISABLED)
	$Map/Player2.set_process_mode(PROCESS_MODE_DISABLED)
<<<<<<< HEAD
	goto_main_menu.emit("end_game_screen")
	$Sounds/battle_theme.stop()
=======
	game_over.emit(loser_id)
>>>>>>> 9a0716e8f9ec99bae5617f52486ac0bad456ab07
