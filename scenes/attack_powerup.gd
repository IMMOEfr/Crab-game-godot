extends "res://scenes/powerup.gd"

func modify_player_attributes(player: Node2D) -> void:
	player.attack_speed = 3.0
	player.powerup_timer.start()
