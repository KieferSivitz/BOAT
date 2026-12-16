extends CharacterBody2D

@export
var wind_velocity: Vector2 = Vector2()
@export_range(0.0, 1.0)
var sail_factor: float = 1.0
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

var anchored: bool = true

func _ready():
	if hurtbox:
		hurtbox.body_entered.connect(_area_2d_entered)
	

func get_heading() -> Vector2:
	return Vector2.UP.rotated(self.rotation)

func get_wind_strength(heading: Vector2, wind: Vector2) -> float:
	var wind_angle = wind.angle_to(heading)
	print("wind angle: ", wind_angle)
	if abs(wind_angle) < (sail_range / 2):
		print("max wind")
		return 1.0
	var wind_strength = (1 + cos(wind_angle)) / (1 + cos(sail_range / 2))
	print(wind_strength)
	return wind_strength

func is_anchored() -> bool:
	return anchored

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("steer-left"):
		self.rotate(-steer_speed * delta)
	if Input.is_action_pressed("steer-right"):
		self.rotate(steer_speed * delta)

	var boat_heading: Vector2 = get_heading()
	self.velocity = get_heading() * self.velocity.length()

	# velocity from sail
	var wind_accel: Vector2 = $Sail.get_gravity()
	print("sail gravity: ", wind_accel)
	var wind_vector: Vector2 = wind_accel * delta * get_wind_strength(boat_heading, wind_accel)

	# velocity from current
	var current_vector: Vector2 = get_gravity() * delta

	# velocity from anchor

	# total velocity
	var total_vector: Vector2 = self.velocity + wind_vector + current_vector
	if total_vector.length() < min_sail_speed:
		total_vector = boat_heading * min_sail_speed

	if not anchored:
		self.velocity = self.velocity.slerp(total_vector, 0.01)
	else:
		self.velocity = self.velocity.slerp(Vector2(), 0.1)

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

	for action in ["lower-anchor", "raise-anchor"]:
		if _event.is_action_pressed(action):
			var action_event = InputEventAction.new()
			action_event.action = action
			action_event.pressed = true
			Input.parse_input_event(action_event)

func _unhandled_input(_event: InputEvent) -> void:
	if _event is InputEventAction:
		match _event.action:
			"lower-anchor":
				anchored = true
			"raise-anchor":
				anchored = false

func update_debug_gui() -> void:
	var heading: Vector2 = get_heading()
	var sail_vector: Vector2 = get_velocity()
	var wind_vector: Vector2 = $Sail.get_gravity()

	$CanvasLayer/DebugGUI/Heading.set_text("Heading: %v" % heading)
	$CanvasLayer/DebugGUI/SailVector.set_text("Sail: %s" % sail_vector.length())
	$CanvasLayer/DebugGUI/WindVector.set_text("Wind: %v" % wind_vector)
	$CanvasLayer/DebugGUI/Anchored.set_text("Anchored: %s" % anchored)

func _area_2d_entered(body):
	health -= 1
	boat_visuals.take_damage()
	if health <= 0:
		print("Loser")
		health = 5
