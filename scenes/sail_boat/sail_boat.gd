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

var anchored: bool = true

func get_heading() -> Vector2:
	return Vector2.UP.rotated(self.rotation)

func get_wind_strength() -> float:
	var wind_angle = wind_velocity.angle_to(get_heading())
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

	self.velocity = get_heading() * self.velocity.length() + get_gravity() * delta

	# velocity from sail
	var wind_vector = get_heading() * get_wind_strength() * sail_factor * wind_velocity.length()
	if wind_vector.length() < min_sail_speed:
		print("min sail")
		wind_vector = wind_vector.normalized() * min_sail_speed

	# velocity from current

	# velocity from anchor

	if not anchored:
		self.velocity = self.velocity.slerp(wind_vector, 0.01)
	else:
		self.velocity = self.velocity.slerp(Vector2(), 0.1)

	var _collision = move_and_slide()

	if self.velocity.length_squared() > 1.0:
		$SternWake.set_emitting(true)
	else:
		$SternWake.set_emitting(false)
	boat_visuals.update_dir(Vector2.from_angle(rotation - (PI / 2)) * 100)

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
