extends Area2D


func _on_body_entered(body: RigidBody2D) -> void:
	body._on_body_entered()
	
