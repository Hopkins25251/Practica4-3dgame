extends Control

@onready var credits_panel = $CreditsPanel
@onready var message_label = $MessageLabel

func _ready():
	credits_panel.visible = false
	message_label.text = ""

func _on_new_game_pressed():
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")

func _on_load_game_pressed():
	if FileAccess.file_exists("user://savegame.save"):
		# Implement actual loading logic here
		# For now, just load the level
		get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")
	else:
		message_label.text = "No save file found!"
		await get_tree().create_timer(2.0).timeout
		message_label.text = ""

func _on_credits_pressed():
	credits_panel.visible = true

func _on_close_credits_pressed():
	credits_panel.visible = false

func _on_quit_pressed():
	get_tree().quit()
