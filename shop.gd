extends Node2D
@onready var pizza_label: Label = $"CanvasLayer/Pizza Chips/Label"
@onready var dice_label: Label = $"CanvasLayer/Dice Rolls/Label"
@onready var coins_label: Label = $CanvasLayer/Coins/Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pizza_label.text = "Chips: " + str(Game.pizza_chips)
	dice_label.text = "Rolls: " + str(Game.dice_rolls)
	coins_label.text = "$" + str(Game.coins)



	
		
