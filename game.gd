extends Node2D

@export var bake_time := 6.0
@export var deliver_time := 40.0
@export var base_pay := 10
@export var tip := 5
@export var late_penalty := 15

@onready var player: CharacterBody2D = $CharacterBody2D
@onready var shop: Area2D = $PizzaTake
@onready var bake_bar : ProgressBar = $BakeBar
@onready var order_timer: Timer = $OrderTimer
@onready var info: Label = $CanvasLayer/InfoLabel
@onready var shop_buttom: Button = $CanvasLayer/ShopButton
@onready var order_label: Label = $CanvasLayer/OrderLabel

var shop_open := false
var coins := 0
var next_id := 0
var bake_progress := 0.0
var last_message := "Press the button to open the shop"

var orders := []


func _ready() -> void:
	bake_bar.hide()
	update_screen()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if shop_open:
		update_baking(delta)
	update_patience(delta)
	handle_interact()
	update_screen()

func update_backing(delta: float) -> void:
	var baking = find_order("baking")
	
	if baking == null:
		backing = find_order("waiting")
		if baking == null:
			bake_bar.hide()
			return
		baking.state ="baking"
		bake_progress = 0.0
		
	bake_bar.show()
	bake_progress += delta
	bake_bar.value = bake_progress / bake_time * 100.0
	
	if bake_progress >= bake_time:
		baking.state = "ready"
		bake_progress = 0.0
		last_message = "A Pizza is ready! Go to The Shop and Press E"
	
func update_patience(delta: float) -> void:
		for order in orders:
			order.time_left -= delta
			var bar: ProgressBar = order.house.get_node("Bar")
			bar.value = max(order.time_left, 0.0)
			if order.time_left < 0.0:
				bar.modulate = Color.RED
			elif order.time_left < deliver_time / 2.0:
				bar.modulate = Color.YELLOW
			else:
				bar.modulate = Color.GREEN
				
func handle_interact() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
			
	if shop.overlaps_body(player):
		var picked := 0
		for order in orders:
			if order.state == "ready"
			order.state = "carrying"
			picked += 1
		if picked > 0:
			last_message = "Picked up %d pizza(s). Deliver them!" % picked
		else:
			last_message = "No pizza is ready yet"
		return
			
	for order in orders:
		if order.state == "carry" and order.house.overlaps_body(player):
			deliver(order)
			return
				
func deliver(order: Dictionary) -> void:
	var pay := base_pay
	text := "On time"
	
	if order.time_left > deliver_time / 2.0:
		pay += tip
		text = "Early! Tip +%d" % tip
	elif order_timer
				

	# Pressing E during the game
	if Input.is_action_just_pressed("interact"):
		if not has_pizza and shop.overlaps_body(player):
			# Take a pizza, pick a random house
			has_pizza = true
			target = get_tree().get_nodes_in_group("houses").pick_random()
			show_sign_at(target, "Deliver here")
		elif has_pizza and target.overlaps_body(player):
			# Deliver it
			has_pizza = false
			score += 1
			show_sign_at(shop, "Take Pizza!")
			
	info.text = "Score: %d    Time: %d" % [score, int(ceil(timer.time_left))]


func show_sign_at(place: Node2D, text: String) -> void:
	sign_label.text = text
	sign_label.position = place.position + Vector2(0, -60)
		
func _on_game_timer_timeout() -> void:
	game_over = true
	sign_label.hide()
	info.text = "TIME's UP! Score: %dn\nPress E to play again" % score
