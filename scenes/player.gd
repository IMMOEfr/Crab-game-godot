extends CharacterBody2D

@export var speed = 500.0
@export var attack_speed = 1.0
@export var jump_velocity = -500.0

enum STATE {IDLE, WALK, JUMP, ATTACK}
var current_state = STATE.IDLE
var movement_state = STATE.IDLE  # Tracks movement separate from animation state
var set_walking_sfx: bool = false
var instance 
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var player_sfx: AudioStreamPlayer = $PlayerSFX
@onready var marker_2d: Marker2D = $Marker2D
@onready var powerup_timer: Timer = $PowerupTimer
var jump_sfx = preload("res://sounds/Jump 1.wav")
var attack_sfx = preload("res://sounds/movement-swipe-whoosh-1-186575.mp3")
var walk_sfx = preload("res://sounds/sand_step.mp3")
var killzone = preload("res://scenes/player_killzone.tscn")

func _physics_process(delta: float) -> void:
	# Add gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Handle movement
	handle_movement()
	# Handle actions (jump and attack)
	handle_actions()
	# Update animation
	update_animation()
	move_and_slide()

func handle_movement() -> void:
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed
		movement_state = STATE.WALK if is_on_floor() else movement_state
		if movement_state == STATE.WALK and !set_walking_sfx and is_on_floor():
			set_walking_sfx = true
			player_sfx.stream = walk_sfx
			player_sfx.play()
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		movement_state = STATE.IDLE if is_on_floor() else movement_state

func handle_actions() -> void:
	# Handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		start_jump()
	
	# Handle attack
	if Input.is_action_just_pressed("attack_up") and current_state != STATE.ATTACK:
		start_attack()

func start_jump() -> void:
	velocity.y = jump_velocity
	animated_sprite.play("jump")
	player_sfx.stream = jump_sfx
	player_sfx.play()
	current_state = STATE.JUMP if current_state != STATE.ATTACK else STATE.ATTACK

func start_attack() -> void:
	current_state = STATE.ATTACK
	#instantiate killzone
	instance = killzone.instantiate()
	add_child(instance)
	instance.global_position = marker_2d.global_position
	animated_sprite.play("attack_up")
	player_sfx.stream = attack_sfx
	player_sfx.pitch_scale = randf_range(0.85, 1.1)
	player_sfx.play()
	attack_timer.start(0.5 / attack_speed)

func update_animation() -> void:
	match current_state:
		STATE.IDLE, STATE.WALK:
			if movement_state == STATE.WALK:
				animated_sprite.play("walk")
			else:
				animated_sprite.play("idle")
		# JUMP and ATTACK animations are handled in their respective start functions

func _on_animation_finished() -> void:
	match current_state:
		STATE.JUMP:
			current_state = movement_state

func _on_attack_timer_timeout() -> void:
	if current_state == STATE.ATTACK:
		current_state = movement_state
		instance.queue_free()
		
func _on_player_sfx_finished() -> void:
	if set_walking_sfx:
		set_walking_sfx = false

func _on_powerup_timer_timeout() -> void:
	speed = 500
	attack_speed = 1.0
	jump_velocity = -500
	
