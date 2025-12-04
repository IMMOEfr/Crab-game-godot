extends "res://scenes/powerup.gd"

func modify_player_attributes(player: Node2D) -> void:
	player.jump_velocity = -800
	player.powerup_timer.start()
