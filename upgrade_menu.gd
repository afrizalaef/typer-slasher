extends Control

@onready var wallet_label: Label = %WalletLabel
@onready var buy_button: Button = %SkipPower
@onready var inventory_label: Label = %InventoryLabel

const ITEM_COST: int = 2
const MAX_ITEMS: int = 3

func _ready() -> void:
	# Keep our keyboard navigation snappy! Focus the buy button first
	buy_button.grab_focus()
	
	# Connect our visual button signals to code functions
	buy_button.pressed.connect(_on_buy_button_pressed)
	$BackButton.pressed.connect(_on_back_button_pressed)
	
	# Refresh the display dashboard right on load
	update_shop_ui()

func update_shop_ui() -> void:
	# 1. Update text displays from our global data vault
	wallet_label.text = "Lubrichor Owned: " + str(GlobalData.lubrichor_wallet)
	inventory_label.text = "Owned: " + str(GlobalData.emergency_clears) + " / " + str(MAX_ITEMS)
	
	# 2. Balancing Check: Disable button if maxed out or too poor!
	if GlobalData.emergency_clears >= MAX_ITEMS:
		buy_button.disabled = true
		buy_button.text = "MAXED OUT"
	elif GlobalData.lubrichor_wallet < ITEM_COST:
		buy_button.disabled = true
		buy_button.text = "LACKING LUBRICHOR (Cost: " + str(ITEM_COST) + ")"
	else:
		buy_button.disabled = false
		buy_button.text = "BUY EMERGENCY CLEAR (Cost: " + str(ITEM_COST) + ")"

func _on_buy_button_pressed() -> void:
	# Double check transaction validity before charging
	if GlobalData.lubrichor_wallet >= ITEM_COST and GlobalData.emergency_clears < MAX_ITEMS:
		GlobalData.lubrichor_wallet -= ITEM_COST
		GlobalData.emergency_clears += 1
		
		# Instantly redraw the screen to reflect the purchase!
		update_shop_ui()

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
