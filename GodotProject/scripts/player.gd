extends CharacterBody3D

const SPEED = 5.0
const SPEED_SPRINT = 9.0
const JUMP_VELOCITY = 7.0
const GRAVITY = 9.8

@export var sensitivity = 0.003

@onready var camera_pivot = $CameraPivot
@onready var camera = $CameraPivot/Camera3D
@onready var mesh = $CharacterModel
@onready var animation_player = $CharacterModel/AnimationPlayer

const INVULNERABILITY_DURATION = 1.0
var invulnerability_timer = 0.0

var coins_collected = 0
var total_coins = 0
var health = 100

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	call_deferred("_update_initial_ui")
	total_coins = get_tree().get_nodes_in_group("Coins").size()
	print("Total coins to collect: ", total_coins)
	
	if animation_player:
		print("Available animations: ", animation_player.get_animation_list())

func _process(delta):
	if invulnerability_timer > 0:
		invulnerability_timer -= delta

func _update_initial_ui():
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud:
		hud.update_health(health)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		camera_pivot.rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-30), deg_to_rad(60))

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	# Handle Jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (camera_pivot.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var current_speed = SPEED
	if Input.is_key_pressed(KEY_SHIFT):
		current_speed = SPEED_SPRINT
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		# Rotate mesh to face movement direction
		var look_direction = Vector2(velocity.z, velocity.x)
		if look_direction.length() > 0 and mesh:
			mesh.rotation.y = atan2(velocity.x, velocity.z)
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
	_update_animations()
	
	# Check for fall into void
	if global_position.y < -20.0:
		die()

func _update_animations():
	if not animation_player:
		return
		
	# Standard animation names from the library
	var anim_idle = "Idle"
	var anim_run = "Run"
	var anim_sprint = "Sprint"
	var anim_jump = "Jump"
	var anim_walk = "Walk"
	
	if is_on_floor():
		if velocity.length() > 0.1:
			var is_sprinting = Input.is_key_pressed(KEY_SHIFT)
			if is_sprinting:
				if animation_player.has_animation(anim_sprint):
					animation_player.play(anim_sprint)
				elif animation_player.has_animation(anim_run):
					animation_player.play(anim_run)
			elif animation_player.has_animation(anim_walk):
				animation_player.play(anim_walk)
			elif animation_player.has_animation(anim_run):
				# Fallback to run if walk doesn't exist
				animation_player.play(anim_run)
		else:
			if animation_player.has_animation(anim_idle):
				animation_player.play(anim_idle)
	else:
		if animation_player.has_animation(anim_jump):
			animation_player.play(anim_jump)

func collect_coin():
	coins_collected += 1
	# Emit signal or update HUD here
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud:
		hud.update_coins(coins_collected)
		
	if coins_collected >= total_coins:
		if hud and hud.has_method("show_victory"):
			hud.show_victory()

func take_damage(amount):
	if invulnerability_timer > 0:
		return
		
	health -= amount
	invulnerability_timer = INVULNERABILITY_DURATION
	
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud:
		hud.update_health(int(health))
	
	if health <= 0:
		die()

func die():
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud and hud.has_method("show_game_over"):
		hud.show_game_over()
	else:
		# Fallback if HUD not found or method missing
		get_tree().reload_current_scene()
