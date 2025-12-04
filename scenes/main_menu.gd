extends Control

@onready var high_score_label: Label = $HighScoreLabel
@onready var button: Button = $VBoxContainer/Button

func _ready() -> void:
	if Global.high_sec < 10:
		high_score_label.text = "HIGH SCORE: " + str(Global.high_min) + ":0" + str(Global.high_sec)
	else:
		high_score_label.text = "HIGH SCORE: " + str(Global.high_min) + ":0" + str(Global.high_sec)


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
