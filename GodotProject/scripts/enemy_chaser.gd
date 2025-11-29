extends CharacterBody3D

@export var speed = 2.5
@export var detection_range = 10.0
@export var damage = 25
var player = null

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _physics_process(delta):
	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance < detection_range:
			var direction = (player.global_position - global_position).normalized()
			velocity = direction * speed
			look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
			move_and_slide()
			
			for i in get_slide_collision_count():
				var collision = get_slide_collision(i)
				var collider = collision.get_collider()
				if collider.is_in_group("Player") and collider.has_method("take_damage"):
					collider.take_damage(damage * delta)
