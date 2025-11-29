extends Area3D

var direction = Vector3.ZERO
var speed = 20.0
var lifetime = 5.0
var damage = 20

func _process(delta):
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _on_body_entered(body):
	if body.is_in_group("Player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
