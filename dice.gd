extends RigidBody3D

@export var maxForce = 50

@onready var faces: Node3D = $Faces

var isRolling = false
var hasRolled = false
var timer = 0.0
var delay = 0.5

func _physics_process(delta):
	var moving = angular_velocity.length() > 0.01 or linear_velocity.length() > 0.01
	
	if moving:
		timer = 0.0
		isRolling = true
		hasRolled = true
	else: 
		timer += delta
		if timer >= delay:
			isRolling = false
			
	
	if Input.is_action_just_pressed("ui_accept") and Game.dice_rolls != 0:
		roll_dice()
	
	
		
	
	if hasRolled and not isRolling: 
		var result = get_number()
		print(result)
		if result == 1:
			Game.pizza_chips -= 2
			Game.msg = "You lost 2 chips"
		elif result == 2:
			Game.pizza_chips -= 3
			Game.msg = "You lost 3 chips"
		elif result == 3:
			Game.pizza_chips -= 1
			Game.msg = "You lost 1 chip"
		elif result == 4:
			Game.pizza_chips += 1
			Game.msg = "You won 1 chip"
		elif result == 5:
			Game.pizza_chips += 2
			Game.msg = "You won 2 chips"
		elif result == 6:
			Game.pizza_chips += 4 
			Game.msg = "Jackpot, you won 4 chips"
		hasRolled = false
		Game.dice_rolls -= 1
		
	
func get_number(): 
	var lowest_y 
	var number 
	
	for node in faces.get_children():
		var y_value = node.global_position.y
		
		if lowest_y == null || y_value < lowest_y:
			lowest_y = y_value
			number = node.name
	
	return int(str(number))
	
	
func roll_dice():
		if isRolling: return
		
		var rng = RandomNumberGenerator.new()
		var randomDirection = [-1, 1]
		var force = Vector3.ZERO
		
		force.x = rng.randi_range(10, maxForce) * randomDirection.pick_random()
		force.z = rng.randi_range(10, maxForce) * randomDirection.pick_random()
		apply_torque_impulse(force)
		
	

	
