extends Node

#TODO: 
	#change powerup asset to fit beach setting
	#decrease map size to reach farther balloons easier
	#possible dash system
	#powerup pick sfx and vfx
	
@export var balloon_scene: PackedScene
@onready var jump_powerup_scene: PackedScene = preload("res://scenes/jump_powerup.tscn")
#@onready var movement_powerup_scene: PackedScene = preload("res://scenes/movement_powerup.tscn")
@onready var attack_powerup_scene: PackedScene = preload("res://scenes/attack_powerup.tscn")
@onready var start_timer: Timer = $StartTimer
@onready var spawn_timer: Timer = $BalloonSpawnTimer
@onready var power_spawn_timer: Timer = $PowerTimer
@onready var timer_label: Label = $game_ui/TimerLabel
@onready var game_over: Control = $game_ui/Control
@onready var reset_button: Button = $game_ui/Control/GameoverLabel/ResetButton
@onready var high_score_label: Label = $game_ui/Control/HighScoreLabel
@onready var score_label: Label = $game_ui/Control/ScoreLabel
@onready var game_over_music: AudioStreamPlayer = $game_ui/AudioStreamPlayer
@onready var pop_sfx: AudioStreamPlayer = $game_ui/AudioStreamPlayer2
@onready var warning: TextureRect = $Warning
@onready var warning_signal: AudioStreamPlayer = $WarningSignal

var colors = [Color(1.0, 0.0, 0.0, 1.0),
		  Color(0.0, 1.0, 0.0, 1.0),
		  Color(0.0, 0.0, 1.0, 1.0)]

var rng = RandomNumberGenerator.new()
var set_sec = 0
var set_minute = 0
var difficulty = 1
var balloon_spawn: float = 3
var r: float = 0
var b: float = 0
var g: float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset_button.pressed.connect(_on_new_game)
	start_timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	set_sec += 1 * delta
	if set_sec > 60 and set_sec < 61:
		set_sec = 0
		set_minute += 1
	if set_sec < 10:
		timer_label.text = "TIME: " + str(int(set_minute)) + ":0" + str(int(set_sec))
	else:
		timer_label.text = "TIME: " + str(int(set_minute)) + ":" + str(int(set_sec))
func _on_start_timer_timeout() -> void:
	spawn_timer.start(balloon_spawn)
	power_spawn_timer.start(rng.randf_range(1,5))

func _on_power_timer_timeout() -> void:
	var powerup = powerup_spawner()
	add_child(powerup)
	update_power_spawn_timer()
	
func powerup_spawner():
	var powerup_scene = choose_random_powerup_scene()
	var powerup = powerup_scene.instantiate()
	var powerup_spawn_location = $PowerupPath/PowerupPathLocation
	powerup.position = powerup_spawn_location.position
	powerup.position.x = rng.randf_range(3,800)
	powerup.position.y = 515
	return powerup
	
func choose_random_powerup_scene() -> PackedScene:
	var powerup_scenes = [attack_powerup_scene, jump_powerup_scene]
	return powerup_scenes[rng.randi_range(0, powerup_scenes.size() - 1)]

func update_power_spawn_timer():
	power_spawn_timer.start(rng.randf_range(10,50))

func _on_spawn_timer_timeout() -> void:
	r = rng.randf_range(0,1)
	b = rng.randf_range(0,1)
	g = rng.randf_range(0,1)
	var balloon = balloon_spawner()
	add_child(balloon)
	balloon.game_over.connect(_on_game_over)
	balloon.close_call.connect(_close_call)
	balloon.balloon_pop.connect(_end_close_call)
	update_spawn_timer()

func balloon_spawner():
	var balloon = balloon_scene.instantiate()
	balloon.modulate = Color(r,b,g)
	var balloon_spawn_location = $BalloonPath/BalloonSpawnLocation
	balloon_spawn_location.progress_ratio = randf()
	var direction = balloon_spawn_location.rotation + PI / 2
	balloon.position = balloon_spawn_location.position
	balloon.position.y = 20 #fixed y spawn for balloons
	direction += randf_range(-PI / 4, PI / 4)
	balloon.rotation = direction
	var velocity = Vector2(randf_range(150.0, 250.0) * (difficulty/20), 0.0) 
	balloon.linear_velocity = velocity.rotated(direction)
	# Adjust sway parameters based on difficulty if desired
	if difficulty > 6:
		balloon.sway_frequency = 2.0 + (difficulty * 0.2)  # Increases with difficulty
		balloon.sway_amplitude = 50.0 * (1.0 / difficulty)  # Decreases with difficulty

	#balloon.modulate = colors[randi() % colors.size()]
	return balloon
	
func update_spawn_timer():
	if difficulty == 10: #hardest difficulty
		balloon_spawn = 0.7
	else:
		var number = int(set_sec/25) #difficulty increase every 25 secs
		if number == difficulty: #25s has passed
			difficulty +=1 #increase difficulty
			balloon_spawn = (balloon_spawn - 0.4) if balloon_spawn >= 0.7 else 0.7 #shorten balloon spawn time
	spawn_timer.start(balloon_spawn)

func _on_game_over():
	Global.update_high_score(set_minute, set_sec)
	if set_sec < 10:
		score_label.text = "TIME: " + str(int(set_minute)) + ":0" + str(int(set_sec))
		high_score_label.text = "BEST TIME: " + str(Global.high_min) + ":0" + str(Global.high_sec)
	else:
		score_label.text = "TIME: " + str(int(set_minute)) + ":" + str(int(set_sec))
		high_score_label.text = "BEST TIME: " + str(Global.high_min) + ":" + str(Global.high_sec)
	start_timer.stop()
	spawn_timer.stop()
	pop_sfx.play()
	game_over.show()
	game_over_music.play()
	get_tree().paused = true

func _on_new_game():
	set_sec = 0
	set_minute = 0
	difficulty = 1
	balloon_spawn = 3
	get_tree().paused = false
	get_tree().reload_current_scene()

func _close_call():
	if not warning.visible:
		warning_signal.play()
		warning.show()

func _end_close_call():
	warning.hide()
