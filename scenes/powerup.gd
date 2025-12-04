extends Node2D
@onready var powerup: AnimatedSprite2D = $AnimatedSprite2D
var player: Node2D = null  # Will store reference to player
var is_pickup: bool = false
# Called when the node enters the scene tree for the first time.
signal has_powerup

func _ready() -> void:
	powerup.play("default")
	player = get_tree().get_first_node_in_group("player")
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#if player enters collision area queue_free
	pass
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and is_pickup:
		emit_signal("has_powerup")
		print("picked up")
		modify_player_attributes(body)
		queue_free()

func modify_player_attributes(player: Node2D) -> void:
	pass
#modifyable attributes:
#attack speed
#jump
#movement speed
	#player.jump_velocity = -800
	#player.attack_speed = 5.0
	#player.speed += 500  # Example: Increase player speed
	#player.powerup_timer.start()  # Start the timer to reset the attribute
	
func _on_animated_sprite_2d_animation_finished() -> void:
	is_pickup = true
