extends Node3D
@onready var pizza_label: Label = $"Pizza Chips/Label"
@onready var dice_label: Label = $"Dice Rolls/Label"
@onready var coins_label: Label = $Coins/Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pizza_label.text = "Chips: " + str(Game.pizza_chips)
	dice_label.text = "Rolls: " + str(Game.dice_rolls)
	coins_label.text = "$" + str(Game.coins)
	
	
	if Game.dice_rolls == 0:
		Game.msg = "Go and buy more dice rolls"
		
	if Game.pizza_chips == 0:
		Game.msg = "Go and buy more pizza chips"
		
	if Game.coins == 0:
		Game.msg = "Go and earn, you junkie!"
