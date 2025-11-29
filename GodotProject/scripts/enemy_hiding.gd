extends CharacterBody3D

@export var detection_range = 4.0
@export var damage = 35
@onready var mesh = $Dummy_Base

var player = null
var is_hidden = true

func _ready():
	player = get_tree().get_first_node_in_group("Player")
	mesh.visible = false

func _process(delta):
	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance < detection_range and is_hidden:
			appear()
		elif distance > detection_range * 1.5 and not is_hidden:
			hide_enemy()
			
	if not is_hidden:
		move_and_slide()
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			if collider.is_in_group("Player") and collider.has_method("take_damage"):
				collider.take_damage(damage * delta)

func appear():
	is_hidden = false
	mesh.visible = true
	# Play surprise animation or sound

func hide_enemy():
	is_hidden = true
	mesh.visible = false
