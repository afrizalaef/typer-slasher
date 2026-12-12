extends Control

# Use unique names or direct paths to grab your buttons

@onready var arcade_button: Button = $VBoxContainer/ArcadeModeButton
@onready var chill_button: Button = $VBoxContainer/ChillModeButton
@onready var upgrade_button: Button = $VBoxContainer/UpgradeButton
@onready var achievement_button: Button = $VBoxContainer/AchievementButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready() -> void:
	# Forces the game to focus the Start button immediately on boot.
	# The player can instantly use Up/Down arrow keys from here!
	arcade_button.grab_focus()

func _on_arcade_button_pressed() -> void:
	GlobalData.current_game_mode = "arcade"
	get_tree().change_scene_to_file("res://main_game.tscn")
	
func _on_chill_mode_button_pressed() -> void:
	GlobalData.current_game_mode = "chill"
	get_tree().change_scene_to_file("res://main_game.tscn")
	# Q? Chill mode still use the same arcade word pool
	
func _on_upgrade_button_pressed() -> void:
	get_tree().change_scene_to_file("res://upgrade_menu.tscn")
	
func _on_achievement_button_pressed() -> void:
	get_tree().change_scene_to_file("res://achievement_menu.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
