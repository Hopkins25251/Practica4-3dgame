extends CharacterBody3D

@export var speed = 3.0
@export var attack_range = 3.0
@export var damage = 40

enum State { IDLE, CHASE, ATTACK }
var current_state = State.IDLE
var player = null
var health = 100

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _physics_process(delta):
	match current_state:
		State.IDLE:
			if player and global_position.distance_to(player.global_position) < 15.0:
				current_state = State.CHASE
		State.CHASE:
			if player:
				var direction = (player.global_position - global_position).normalized()
				velocity = direction * speed
				look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
				move_and_slide()
				if global_position.distance_to(player.global_position) < attack_range:
					current_state = State.ATTACK
		State.ATTACK:
			if player:
				look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
				if global_position.distance_to(player.global_position) > attack_range:
					current_state = State.CHASE
				elif player.has_method("take_damage"):
					player.take_damage(damage * delta)

func take_damage(amount):
	health -= amount
	if health <= 0:
		queue_free()
