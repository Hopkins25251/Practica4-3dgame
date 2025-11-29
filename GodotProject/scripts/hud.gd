extends CanvasLayer

@onready var coin_label = $Control/CoinLabel
@onready var health_bar = $Control/HealthBar
@onready var time_label = $Control/TimeLabel
@onready var pause_menu = $Control/PauseMenu
@onready var victory_menu = $Control/VictoryMenu
@onready var game_over_menu = $Control/GameOverMenu

var time_elapsed = 0.0
var is_paused = false

func _ready():
	if pause_menu: pause_menu.visible = false
	if victory_menu: victory_menu.visible = false
	if game_over_menu: game_over_menu.visible = false
	
	if health_bar:
		health_bar.max_value = 100
		health_bar.value = 100
		# Set a nice style for the progress bar if possible via code, or rely on theme
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.8, 0.1, 0.1) # Red
		sb.set_corner_radius_all(5)
		health_bar.add_theme_stylebox_override("fill", sb)
		
		var sb_bg = StyleBoxFlat.new()
		sb_bg.bg_color = Color(0.2, 0.2, 0.2) # Dark Gray
		sb_bg.set_corner_radius_all(5)
		health_bar.add_theme_stylebox_override("background", sb_bg)

func _process(delta):
	if not is_paused:
		time_elapsed += delta
		var minutes = int(time_elapsed / 60)
		var seconds = int(time_elapsed) % 60
		time_label.text = "Time: %02d:%02d" % [minutes, seconds]

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
	if pause_menu:
		pause_menu.visible = is_paused
	
	if is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func update_coins(amount):
	coin_label.text = "Coins: " + str(amount)

func update_health(amount):
	if health_bar:
		# Animate the value change for a dynamic effect
		var tween = create_tween()
		tween.tween_property(health_bar, "value", float(amount), 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_resume_pressed():
	toggle_pause()

func _on_quit_pressed():
	# Force unpause before leaving to ensure next scene works
	get_tree().paused = false
	is_paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _on_quit_game_pressed():
	get_tree().quit()

func show_victory():
	if victory_menu:
		victory_menu.visible = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = true

func show_game_over():
	if game_over_menu:
		game_over_menu.visible = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = true
