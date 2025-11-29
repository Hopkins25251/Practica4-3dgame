extends CharacterBody3D

@export var waypoints: Array[Node3D]
@export var speed = 2.0
@export var damage = 20
var current_waypoint_index = 0

func _physics_process(delta):
	if waypoints.is_empty():
		return

	var target = waypoints[current_waypoint_index].global_position
	var direction = (target - global_position).normalized()
	
	velocity = direction * speed
	move_and_slide()
	
	if global_position.distance_to(target) < 1.0:
		current_waypoint_index = (current_waypoint_index + 1) % waypoints.size()

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider.is_in_group("Player") and collider.has_method("take_damage"):
			collider.take_damage(damage * delta) # Continuous damage or use a timer for hits
