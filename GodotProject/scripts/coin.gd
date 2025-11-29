extends Area3D

@export var rotation_speed = 2.0

func _process(delta):
	rotate_y(rotation_speed * delta)

func _on_body_entered(body):
	if body.has_method("collect_coin"):
		body.collect_coin()
		queue_free()
