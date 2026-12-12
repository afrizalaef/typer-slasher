extends Node

# Tracks which game mode the player selected
# "arcade" = Timed panic mode
# "chill"  = Infinite practice mode with dynamic WPM tracking
var current_game_mode: String = "arcade"

# -- ACHIEVEMENTS!
var ach_floor_progress_1: bool = false # InputNameHere - Reach floor 10
var ach_floor_progress_2: bool = false # InputNameHere - Reach floor 25
var ach_floor_progress_3: bool = false # InputNameHere - Reach floor 40
var ach_flawless_floor_1: bool = false # InputNameHere - Reach floor 10 w/o Typo
var ach_flawless_floor_2: bool = false # InputNameHere - Reach floor 25 w/o Typo
var ach_flawless_floor_3: bool = false # InputNameHere - Reach floor 40 w/o Typo
# Purchase all modules for X
# Purchase All Modules
# Achieve All Achiements - New Game Mode?

# -- RUN MONITOR (Reset every new game)
var current_run_is_flawless: bool = true

# -- ECONOMY PROGRESSION --
var lubrichor_wallet: int = 0

# -- Shop Inventory (Saved between runs) -- 
var emergency_clears : int = 0
var max_timer_level: int = 0 
