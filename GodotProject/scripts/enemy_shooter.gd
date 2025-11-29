extends CharacterBody3D

@export var projectile_scene: PackedScene
@export var attack_range = 15.0
@export var fire_rate = 3.0

var player = null
var timer = 0.0

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _process(delta):
	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance < attack_range:
			# Look at player but keep upright
			look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
			timer += delta
			if timer >= fire_rate:
				shoot()
				timer = 0.0

func shoot():
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		get_parent().add_child(projectile)
		projectile.global_position = global_position + Vector3(0, 1, 0)
		projectile.direction = (player.global_position - projectile.global_position).normalized()
