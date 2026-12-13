extends Node2D

@export var bake_time := 6.0
@export var deliver_time := 40.0
@export var base_pay := 15
@export var tip := 7
@export var late_penalty := 7

@onready var player: CharacterBody2D = $CharacterBody2D
@onready var shop: Area2D = $PizzaTake
@onready var bake_bar : ProgressBar = $PizzaTake/BakeBar
@onready var order_timer: Timer = $OrderTimer
@onready var info: Label = $CanvasLayer/InfoLabel
@onready var shop_button: Button = $CanvasLayer/ShopButton
@onready var order_label: Label = $CanvasLayer/OrderLabel


var shop_open := false
var coins := 0
var next_id := 0
var bake_progress := 0.0
var last_message := "Press the button to open the shop"

var orders := []


func _ready() -> void:
	bake_bar.hide()

	for house in get_tree().get_nodes_in_group("houses"):
		house.get_node("Bar").hide()

	if not shop_button.toggled.is_connected(_on_shop_button_toggled):
		shop_button.toggled.connect(_on_shop_button_toggled)
	if not order_timer.timeout.is_connected(_on_order_timer_timeout):
		order_timer.timeout.connect(_on_order_timer_timeout)

	update_screen()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shop_open:
		update_baking(delta)
	update_patience(delta)
	handle_interact()
	update_screen()

func update_baking(delta: float) -> void:
	var baking = find_order("baking")
	
	if baking == null:
		baking = find_order("waiting")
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
			if order.state == "ready":
				order.state = "carrying"
				picked += 1
		if picked > 0:
			last_message = "Picked up %d pizza(s). Deliver them!" % picked
		else:
			last_message = "No pizza is ready yet"
		return
			
	for order in orders:
		if order.state == "carrying" and order.house.overlaps_body(player):
			deliver(order)
			return
				
func deliver(order: Dictionary) -> void:
	var pay := base_pay
	var text := "On time"
	
	if order.time_left > deliver_time / 2.0:
		pay += tip
		text = "Early! Tip +%d" % tip
	elif order.time_left < 0.0:
		pay -= late_penalty
		text = "Late! %d" % -late_penalty
	
	coins = max(coins + pay, 0)
	last_message = "%s (%+d coins)" % [text, pay]
	
	order.house.get_node("Bar").hide()
	orders.erase(order)

func _on_order_timer_timeout() -> void:
	var free_houses := []
	for house in get_tree().get_nodes_in_group("houses"):
		if not house_has_order(house):
			free_houses.append(house)
	if free_houses.is_empty():
		return

	var house = free_houses.pick_random()
	var bar: ProgressBar = house.get_node("Bar")
	bar.max_value = deliver_time
	bar.value = deliver_time
	bar.modulate = Color.GREEN
	bar.show()

	next_id += 1
	orders.append({
		"id": next_id,
		"house": house,
		"state": "waiting",
		"time_left": deliver_time,
	})
		
		
func _on_shop_button_toggled(toggled_on: bool) -> void:
	shop_open = toggled_on
	if toggled_on:
		shop_button.text = "Shop: ON"
		last_message = "Shop is open!"
		_on_order_timer_timeout()
		order_timer.start()
	else:
		shop_button.text = "Shop: OFF"
		order_timer.stop()
		
		var canceled := orders.size()
		for order in orders:
			order.house.get_node("Bar").hide()
		orders.clear()
		
		coins = max(coins - canceled * 5, 0)
		last_message = "Shop closed! %d order(s) canceled (-%d coins)" % [canceled, canceled * 5]
		
func update_screen() -> void:
	info.text = "Coins: %d      Carrying: %d\n%s" % [coins, count_state("carrying"), last_message]

	var text := "ORDERS\n"
	for order in orders:
		var status: String = order.state.capitalize()
		if order.state == "baking":
			status = "Baking %d%%" % int(bake_progress / bake_time * 100.0)
		var seconds := int(ceil(max(order.time_left, 0.0)))
		var late := " LATE!" if order.time_left < 0.0 else ""
		text += "%s - %s - %ds%s\n" % [house_name(order.house), status, seconds, late]
	order_label.text = text
	
func find_order(state: String):
	for order in orders:
		if order.state == state:
			return order
	return null
	
func count_state(state: String) -> int:
	var n := 0
	for order in orders:
		if order.state == state:
			n += 1
	return n
	
func house_has_order(house: Node) -> bool:
	for order in orders:
		if order.house == house:
			return true
	return false
	
func house_name(house: Node) -> String:
	var n := str(house.name).trim_prefix("PizzaDelivery")
	if n == "":
		n = "1"
	return "Houses " + n
	
