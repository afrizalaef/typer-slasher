extends Control

@onready var ach_floor_progress_1: RichTextLabel = %FloorProgress1
@onready var ach_floor_progress_2: RichTextLabel = %FloorProgress2
@onready var ach_floor_progress_3: RichTextLabel = %FloorProgress3

@onready var ach_floor_flawless_1: RichTextLabel = %FloorFlawless1
@onready var ach_floor_flawless_2: RichTextLabel = %FloorFlawless2
@onready var ach_floor_flawless_3: RichTextLabel = %FloorFlawless3

#@onready var ach_label_3: RichTextLabel = %AchLabel3

func _ready() -> void:
	$BackButton.grab_focus()
	$BackButton.pressed.connect(_on_back_button_pressed)
	
	render_achievements()

func render_achievements() -> void:
	# Progression Achievement Check
	if GlobalData.ach_:
		ach_floor_progress_1.text = "🏆 Surf-ACE! - [UNLOCKED]\nReached Floor 2 (Depth 10m)"
		ach_floor_progress_1.modulate = Color.GREEN
	else:
		ach_floor_progress_1.text = "🔒 Surf-ACE! - [LOCKED]\nReach Floor 2 (Depth 10m)"
		ach_floor_progress_1.modulate = Color.GRAY
	
	if GlobalData.ach_:
		ach_floor_progress_2.text = "🏆 Going Deeper! - [UNLOCKED]\nReached Floor 3 (Depth 25m)"
		ach_floor_progress_2.modulate = Color.YELLOW
	else:
		ach_floor_progress_2.text = "🔒 Going Deeper! - [LOCKED]\nReach Floor 3 (Depth 25m)"
		ach_floor_progress_2.modulate = Color.GRAY
		
	if GlobalData.ach_:
		ach_floor_progress_3.text = "🏆 Going Deeper! - [UNLOCKED]\nReached Floor 3 (Depth 25m)"
		ach_floor_progress_3.modulate = Color.YELLOW
	else:
		ach_floor_progress_3.text = "🔒 Going Deeper! - [LOCKED]\nReach Floor 3 (Depth 25m)"
		ach_floor_progress_3.modulate = Color.GRAY
		
	# -- Flawless Achievement Check --
	if GlobalData.ach_:
		ach_floor_flawless_1.text = "🏆 Preparation Complete! - [UNLOCKED]\nReached 10m depth without a single typo!"
		ach_floor_flawless_1.modulate = Color.CYAN
	else:
		ach_floor_flawless_1.text = "🔒 Preparation Complete! - [LOCKED]\nReach 10m depth without a single typo!"
		ach_floor_flawless_1.modulate = Color.GRAY
		
	if GlobalData.ach_:
		ach_floor_flawless_2.text = "🏆 Preparation Complete! - [UNLOCKED]\nReached 10m depth without a single typo!"
		ach_floor_flawless_2.modulate = Color.CYAN
	else:
		ach_floor_flawless_2.text = "🔒 Preparation Complete! - [LOCKED]\nReach 10m depth without a single typo!"
		ach_floor_flawless_2.modulate = Color.GRAY
		
	if GlobalData.ach_:
		ach_floor_flawless_3.text = "🏆 Preparation Complete! - [UNLOCKED]\nReached 10m depth without a single typo!"
		ach_floor_flawless_3.modulate = Color.CYAN
	else:
		ach_floor_flawless_3.text = "🔒 Preparation Complete! - [LOCKED]\nReach 10m depth without a single typo!"
		ach_floor_flawless_3.modulate = Color.GRAY

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
