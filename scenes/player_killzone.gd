extends Area2D
@onready var pop: AudioStreamPlayer = $AudioStreamPlayer

func _on_body_entered(body: Node2D) -> void:
	body._on_body_entered()
	pop.play()
