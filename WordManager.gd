extends Node


# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass

#Also Add Strategem Thingy Later

# Words categorized by drilling depth/difficulty
var easy_words: Array[String] = ["dirt", "rock", "coal", "clay", "stone"]
var medium_words: Array[String] = ["copper", "silver", "granite", "tunnel", "ferrium", "leadium"]
var hard_words: Array[String] = ["obsidian", "amethyst", "platinum", "diamond", "quartzite"] # Removed the trailing empty ""

var unique_objects: Array[String] = ["fossillum", "hollowzite", "relic"]
var very_rare_objects: Array[String] = ["lubrichor", "sawitite", "xpenoquitzite"]

# Safeguard tracking variables
var words_typed_since_last_rare: int = 100 # Default to 100 so a rare object CAN drop on word 1 if lucky

func get_random_word(depth: int) -> String:
	# Tick our safety counter forward every time a word request is made
	words_typed_since_last_rare += 1
	# Roll a floating point number between 0.0 and 100.0
	var drop_roll = randf_range(0.0, 100.0)
	
	# 1. Check for Very Rare Objects (1% Chance + Must wait 100 words minimum)
	if drop_roll <= 1.0 and words_typed_since_last_rare >= 100:
		words_typed_since_last_rare = 0 # Reset safety lock back down to 0
		return very_rare_objects.pick_random()
	# 2. Check for Unique Objects (5% Chance)
	if drop_roll > 1.0 and drop_roll <= 6.0:
		return unique_objects.pick_random()
		
		# New Endless Mode Pool Rule
		if GlobalData.current_game_mode == "chill":
			# Combine all tier together
			var full_dictionary = easy_words + medium_words + hard_words
			return full_dictionary.pick_random()
		
	# 3. Fallback to standard depth calculations (94% Chance)
	if depth < 10:
		return easy_words.pick_random()
	elif depth < 25:
		return medium_words.pick_random()
	else:
		return hard_words.pick_random()
		
	## Added Note - Maybe add 2 mode, Length based / Layer based ##
	## Easy - Length Mode
	## Hard - Layer Mode
	
	## Add Category to Wording Group for level selection
	
	## Its an Anime typing slasher game now
	## Boss fight with words too

	## Game Change mode (Easter egg or epic mo) - Bullet hell (non typing), 
	## turn based, rythm
