extends CharacterBody2D
class_name SailBoat

@export
var default_wind_vector: Vector2 = Vector2()
@export_range(0.0, 1.0)
var sail_efficiency: float = 1.0
@export
var sail_range: float = PI / 6
@export
var min_sail_speed: float = 10.0
@export 
var steer_speed: float = 1.0
@export
var boat_mass: float = 10.0
@export 
var boat_visuals: BoatVisuals
@export 
var health: int = 5
@onready 
var hurtbox: Area2D = $Hurtbox
@export 
var inventory: Inventory

var anchored: bool = true
var sail_state: float = 0.0

func _ready():
	if hurtbox:
		hurtbox.body_entered.connect(_area_2d_entered)
	ItemFactory.init()
	var new_item = ItemFactory.instantiate(ItemsList.ITEMS_ENUM.APPLE)
	inventory.insert(new_item.duplicate())

func get_heading() -> Vector2:
	return Vector2.UP.rotated(self.rotation)

func get_wind_strength(heading: Vector2, wind: Vector2) -> float:
	var wind_angle = wind.angle_to(heading)
	if abs(wind_angle) < (sail_range / 2):
		return 1.0
	var wind_strength = (1 + cos(wind_angle)) / (1 + cos(sail_range / 2))
	return wind_strength

func get_current_strength(heading: Vector2, current: Vector2) -> float:
	var current_angle = abs(current.angle_to(heading))
	var current_strength = (sin(current_angle) + 1.0) / 2.0
	return current_strength

func is_anchored() -> bool:
	return anchored

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("steer-left"):
		self.rotate(-steer_speed * delta)
	if Input.is_action_pressed("steer-right"):
		self.rotate(steer_speed * delta)

	var boat_heading: Vector2 = get_heading()

	# velocity from sail
	var wind_vector: Vector2 = $Sail.get_gravity()
	if wind_vector == Vector2():
		wind_vector = default_wind_vector
	var adj_wind_vector: Vector2 = wind_vector * get_wind_strength(boat_heading, wind_vector) * sail_efficiency * sail_state
	adj_wind_vector = get_heading() * adj_wind_vector.length()
	set_wind_indicator(boat_heading, wind_vector)

	# velocity from current
	var current_vector: Vector2 = $Keel.get_gravity()
	var adj_current_vector: Vector2 = current_vector * get_current_strength(boat_heading, current_vector)
	set_current_indicator(boat_heading, current_vector)

	# velocity from anchor

	# total velocity
	var total_vector: Vector2 = adj_wind_vector + adj_current_vector
	if total_vector.length() < min_sail_speed:
		total_vector = boat_heading * min_sail_speed

	# boat mass
	var mass_step_factor: float = 2.0 / (boat_mass + 1.0)
	print("boat mass factor: ", mass_step_factor)

	if not anchored:
		self.velocity = self.velocity.slerp(total_vector, mass_step_factor)
	else:
		self.velocity = self.velocity.slerp(Vector2(), mass_step_factor)

	var _collision = move_and_slide()

	if self.velocity.length_squared() > 1.0:
		$SternWake.set_emitting(true)
	else:
		$SternWake.set_emitting(false)
	boat_visuals.update_dir(Vector2.from_angle(rotation - (PI / 2)) * 100)

	update_debug_gui()

func _input(_event: InputEvent) -> void:
	if _event is InputEventAction:
		return

	for action in ["toggle-anchor", "raise-sail", "lower-sail"]:
		if _event.is_action_pressed(action):
			var action_event = InputEventAction.new()
			action_event.action = action
			action_event.pressed = true
			Input.parse_input_event(action_event)

func _unhandled_input(_event: InputEvent) -> void:
	if _event is InputEventAction:
		match _event.action:
			"lower-sail":
				sail_state = sail_state - 0.5 if sail_state > 0.0 else 0.0
			"raise-sail":
				sail_state = sail_state + 0.5 if sail_state < 1.0 else 1.0
			"toggle-anchor":
				anchored = not anchored

func update_debug_gui() -> void:
	var heading: Vector2 = get_heading()
	var sail_vector: Vector2 = get_velocity()
	var wind_vector: Vector2 = $Sail.get_gravity()
	var current_vector: Vector2 = $Keel.get_gravity()
	var state_string = "half"
	if sail_state >= 1.0:
		state_string = "full"
	elif sail_state <= 0.0:
		state_string = "down"

	$CanvasLayer/DebugGUI/Heading.set_text("Heading: %v" % heading)
	$CanvasLayer/DebugGUI/SailState.set_text("Sail State: %s" % state_string)
	$CanvasLayer/DebugGUI/SailVector.set_text("Speed: %s" % sail_vector.length())
	$CanvasLayer/DebugGUI/WindVector.set_text("Wind: %v" % wind_vector)
	$CanvasLayer/DebugGUI/CurrentVector.set_text("Current: %v" % current_vector)
	$CanvasLayer/DebugGUI/Anchored.set_text("Anchored: %s" % anchored)

func set_wind_indicator(boat_heading: Vector2, wind_heading: Vector2):
	$Sail/WindIndicator.rotation = boat_heading.angle_to(wind_heading)
	$Sail/WindIndicator.visible = wind_heading.length_squared() > 1.0

func set_current_indicator(boat_heading: Vector2, current_heading: Vector2):
	$Keel/CurrentIndicator.rotation = boat_heading.angle_to(current_heading)
	$Keel/CurrentIndicator.visible = current_heading.length_squared() > 1.0

func _area_2d_entered(_body):
	health -= 1
	boat_visuals.take_damage()
	if health <= 0:
		print("Loser")
		health = 5
