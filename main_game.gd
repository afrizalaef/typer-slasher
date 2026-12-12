extends Control

# The % symbol tells Godot to find the node by its unique name, anywhere in this scene!
@onready var word_display: RichTextLabel = %RichTextLabel
@onready var score_label: Label = %ScoreDepthDisplay
@onready var input_field: LineEdit = %LineEdit
@onready var timer_label: Label = %TimerLabel # Hooks into your new visual countdown label
@onready var game_timer: Timer = $Timer # References your functional Timer engine node

var last_valid_input: String = ""
var current_target_word: String = ""
var current_depth: int = 0
var score: int = 0

# WPM Tracker variables
var total_characters_typed: int = 0
var chill_start_time: float = 0.0
var first_word_typed: bool = false

# Active Jammed Mechanics
var is_jammed: bool = false
var target_arrow_sequence: Array[String] = []
var current_arrow_index: int = 0

# Visual Arrow Glyphs for the display box
const ARROWS = ["▲", "▼", "◄", "►"]
const ARROW_NAMES = ["up", "down", "left", "right"]

var game_time_left: int = 60 # Total playthrough time limit in seconds

func _ready() -> void:
	GlobalData.current_run_is_flawless = true # Still Questionable
	input_field.grab_focus() # Automatically focus the text box so the player doesn't have to click it
	input_field.text_changed.connect(_on_text_changed) # Connect the signal that fires every time the player types a letter
	input_field.modulate.a = 0.0 # This makes the line edit 100% invisible!
	
	# Change the branching route state
	if GlobalData.current_game_mode == "arcade":
		# Execute timer, Configure and fire up our countdown ticking loop
		game_timer.wait_time = 1.0
		game_timer.autostart = true
		game_timer.timeout.connect(_on_game_timer_tick)
		game_timer.start()
	else:
		# Chill Mode setup: turn off the timer
		game_timer.stop()
		print("Simulation Ongoing")
	spawn_next_mineral()

func _process(_delta: float) -> void:
	if GlobalData.current_game_mode == "arcade":
		timer_label.text = "DRILL OVERHEATS IN: " + str(game_time_left) + "s"
	else:
		# Chill Simulation Live Speed Display
		if not first_word_typed:
			timer_label.text = "SPEED: 0 WPM"
		else:
			# Calculate total elapsed time in min
			var elapsed_time_seconds = (Time.get_ticks_msec() - chill_start_time) / 1000.0
			
			# Prevent division by zero error
			if elapsed_time_seconds > 0.1:
				var total_words = total_characters_typed / 5.0
				var elapsed_minutes = elapsed_time_seconds / 60
				var current_wpm = int(total_words / elapsed_minutes)
				
				timer_label.text = "SPEED: " + str(current_wpm) + " WPM"

func _on_game_timer_tick() -> void:
	game_time_left -= 1
	if game_time_left <= 0:
		trigger_game_over()
		
func trigger_drill_jam() -> void:
	is_jammed = true
	input_field.editable = false # Lock out the invisible text entry box
	current_arrow_index = 0
	target_arrow_sequence.clear()
	
	# Scaling Difficulty: Determine length of the minigame based on depth
	var sequence_length: int = 3
	if current_depth >= 40:
		sequence_length = 6
	elif current_depth >= 25:
		sequence_length = 4
		
	# Build the random string array
	for i in range(sequence_length):
		var random_index = randi() % 4
		target_arrow_sequence.append(ARROW_NAMES[random_index])
		
	update_arrow_display()

func update_arrow_display() -> void:
	var display_text = "[center][color=yellow]⚠️ DRILL JAMMED! ⚠️[/color]\n"
	
	# Draw arrows: Color completed choices green, leave the rest white
	for i in range(target_arrow_sequence.size()):
		var arrow_name = target_arrow_sequence[i]
		var arrow_glyph = ARROWS[ARROW_NAMES.find(arrow_name)]
		
		if i < current_arrow_index:
			display_text += "[color=green]" + arrow_glyph + "[/color] "
		else:
			display_text += arrow_glyph + " "
			
	display_text += "[/center]"
	word_display.text = display_text
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		
		# --- DUAL-PURPOSE EMERGENCY SKIP POWER (SPACEBAR) ---
		if event.is_action_pressed("ui_select"): # ui_select is mapped to Spacebar by default
			if GlobalData.emergency_clears > 0:
				GlobalData.emergency_clears -= 1
				print("Emergency Skip Utilized! Items Left: ", GlobalData.emergency_clears)
				
				if is_jammed:
					is_jammed = false
					input_field.editable = true
				
				# Instantly wipe the threat and push a fresh rock layer
				spawn_next_mineral()
				return
				
		# --- ACTIVE JAM INPUT LISTENER ---
		if is_jammed:
			var pressed_direction = ""
			if event.is_action_pressed("ui_up"): pressed_direction = "up"
			elif event.is_action_pressed("ui_down"): pressed_direction = "down"
			elif event.is_action_pressed("ui_left"): pressed_direction = "left"
			elif event.is_action_pressed("ui_right"): pressed_direction = "right"
			
			if pressed_direction != "":
				# Check if the player hit the correct arrow sequence index
				if pressed_direction == target_arrow_sequence[current_arrow_index]:
					current_arrow_index += 1
					if current_arrow_index >= target_arrow_sequence.size():
						# Sequence Complete! Clear the Jam event
						is_jammed = false
						input_field.editable = true
						spawn_next_mineral()
					else:
						update_arrow_display()
				else:
					# Typo detected! Reset progress back to the beginning of the combo
					current_arrow_index = 0
					update_arrow_display()

func spawn_next_mineral() -> void:
	input_field.text = "" 
	last_valid_input = "" 
	
	# Evaluate Jam Hazards
	if GlobalData.current_game_mode == "arcade" and current_depth >= 35 and not is_jammed:
		if randf_range(0.0, 100.0) <= 10.0:
			trigger_drill_jam()
			return # Stop execution here so it doesn't print a normal word over our arrows!
	
	current_target_word = WordManager.get_random_word(current_depth)
	word_display.text = current_target_word
	score_label.text = "Depth: " + str(current_depth) + "m | Score: " + str(score)
	
func _on_text_changed(new_text: String) -> void:
	if new_text == "":
		last_valid_input = ""
		return
		
	if current_target_word.begins_with(new_text):
		last_valid_input = new_text
		if new_text == current_target_word:
			drill_success()
		else:
			update_word_highlighting(new_text)
	else:
		# -- TYPO DETECTOR
		GlobalData.current_run_is_flawless = false
		
		input_field.text = last_valid_input
		input_field.caret_column = input_field.text.length()
		
func drill_success() -> void:
	# Start our stopwatch anchor the split-second they smash word #1
	if not first_word_typed:
		chill_start_time = Time.get_ticks_msec()
		first_word_typed = true
		
	# Add the word length to our total keystroke calculation pool
	total_characters_typed += current_target_word.length()
	current_depth += 1
	
	# --- EXPLOIT PROTECTION CHECK ---
	if GlobalData.current_game_mode == "chill":
		# Player get no rewards
		score = 0
		print("Simulation Mode - Reward Disabled")
	
	else:
	
		# --- ARCADE REWARD SYSTEM ---
		if WordManager.very_rare_objects.has(current_target_word):
			# Handle ultra-rare drops
			if current_target_word == "sawitite":
				# It's a meme! Give the player absolutely nothing for their efforts
				print("Meme dropped! No rewards earned.")
			else:
				# Give rare upgrade token currency instead of basic points!
				# (We print to terminal for now, we can add a visual upgrade meter next!)
				print("EARNED UPGRADE CURRENCY FROM: ", current_target_word)
				score += 10 # small baseline score bump
		
		elif WordManager.unique_objects.has(current_target_word):
			# Unique objects award massive baseline score bonuses
			score += current_target_word.length() * 50 # 5x multiplier!
			print("FOUND UNIQUE ANTIQUE: ", current_target_word)
			
		else:
			# Standard depth rocks award normal points calculation
			score += current_target_word.length() * 10
	
	# -- Evaluate In-Game Achievements Unlocks (Mostly Floor Progress Tho)
	if GlobalData.current_game_mode == "arcade":
		if current_depth >= 10 and not GlobalData.ach_floor_progress_1:
			GlobalData.ach_floor_progress_1 = true
			print("🏆 UNLOCKED: Surf-ACE!")
			
			if GlobalData.current_run_is_flawless and not GlobalData.ach_flawless_floor_1:
				GlobalData.ach_flawless_floor_1 = true
				print("🏆 UNLOCKED: Preparation Complete!")
		
		if current_depth >= 25 and not GlobalData.ach_floor_progress_2:
			GlobalData.ach_floor_progress_2 = true
			print("🏆 UNLOCKED: Going Deeper!")
			
			if GlobalData.current_run_is_flawless and not GlobalData.ach_flawless_floor_2:
				GlobalData.ach_flawless_floor_2 = true
				print("🏆 UNLOCKED: All Systems Green")
	
	# Spawn next rock layer block
	spawn_next_mineral()

func update_word_highlighting(typed_text: String) -> void:
	var remaining_text = current_target_word.right(current_target_word.length() - typed_text.length())
	word_display.text = "[color=green]" + typed_text + "[/color]" + remaining_text

func trigger_game_over() -> void:
	game_timer.stop()
	input_field.editable = false # Block keyboard text entry entirely
	word_display.text = "[color=red]DRILL OVERHEATED![/color]"
	
	# -- CALCULATE LUBRICHOR REWARD PROGRESSION --
	var currency_earned: int = 0
	
	# -- Only award player with arcade mode with certain condition: --
	if GlobalData.current_game_mode == "arcade" and current_depth >= 6:
		if current_depth < 10:
			currency_earned = 1 #Tier 1 payout
		elif current_depth < 25:
			currency_earned = 2 #Tier 2 payout
		else:
			currency_earned = 3 #Tier 3 upward payout (Q? Might Add More)

		# Deposit directly into global wallet
		GlobalData.lubrichor_wallet += currency_earned
		
	# Score tracking panel
	if currency_earned > 0:
		score_label.text = "Run's Over! Earned: " + str(currency_earned) + " Lubrichor"
	else:
		score_label.text = "Run's Over! Keep Drilling to get Upgrades!"
	
	print("Final Score: ", score, " Depth: ", current_depth, " Total Lubrichor: ", GlobalData.lubrichor_wallet)
