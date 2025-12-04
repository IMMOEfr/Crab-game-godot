extends RigidBody2D
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D
@onready var finish_pop: Timer = $FinishPop
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@export var sway_frequency := 2.0  # How fast it sways side to side
@export var sway_amplitude := 50.0  # How far it sways side to side
#@export var fall_speed := 30.0     # How fast it falls

signal game_over
signal close_call
signal balloon_pop

var close_call_trigger = false
var touched_ground = false
var warning_distance: float = 50
var ground: float = 582
var player: Node2D = null  # Will store reference to player
var time_passed := 0.0
var initial_velocity := Vector2.ZERO

func _ready() -> void:
	close_call_trigger = false
	touched_ground = false 
	player = get_tree().get_first_node_in_group("player")
	initial_velocity = linear_velocity
	
func _process(delta: float) -> void:
	time_passed += delta
#
	## Calculate the sideways movement using a sine wave
	var sway = sin(time_passed * sway_frequency) * sway_amplitude
#
	## Create the new velocity by combining:
	## 1. Downward movement
	## 2. Original horizontal movement
	## 3. Swaying movement
	#var new_velocity = Vector2(
		#initial_velocity.x + sway_amplitude * cos(time_passed * sway_frequency),
		#fall_speed
	#)
#
	#linear_velocity = new_velocity
	#
	var distance_to_player = global_position.distance_to(player.global_position)
	if position.y > 500:
		print(distance_to_player)
		if distance_to_player > warning_distance and !close_call_trigger:
			close_call_trigger = true
			emit_signal("close_call")
	if position.y >= 590:
		touched_ground = true
		close_call_trigger = false
		cpu_particles_2d.emitting = true

func _on_body_entered() -> void:
	cpu_particles_2d.emitting = true

func _on_cpu_particles_2d_finished() -> void:
	if close_call_trigger:
		emit_signal("balloon_pop")
	if touched_ground:
		emit_signal("game_over")
	
	queue_free()
	
