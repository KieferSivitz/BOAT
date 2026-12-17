extends CharacterBody2D

signal damaged(amount)

@export
var wind_velocity: Vector2 = Vector2()
@export_range(0.0, 1.0)
var sail_factor: float = 1.0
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
	add_to_group("player")
	damaged.connect(_take_damage)

	if hurtbox:
		hurtbox.body_entered.connect(_body_2d_entered)
		hurtbox.area_entered.connect(_area_2d_entered)
	

func get_heading() -> Vector2:
	return Vector2.UP.rotated(self.rotation)

func get_wind_strength() -> float:
	var angle = wind_velocity.angle_to(get_heading())
	return (cos(angle) / 2) + 0.5

func is_anchored() -> bool:
	return anchored

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("steer-left"):
		self.rotate(-steer_speed * delta)
	if Input.is_action_pressed("steer-right"):
		self.rotate(steer_speed * delta)

	self.velocity = get_heading() * self.velocity.length() + get_gravity() * delta
	#print(get_gravity())
	var wind_vector = get_heading() * get_wind_strength() * sail_factor * wind_velocity.length() 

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

func _area_2d_entered(_body):
	damaged.emit(2)

func _body_2d_entered(_body):
	damaged.emit(1)

func _take_damage(amount):
	health -= amount
	boat_visuals.take_damage()
	if health <= 0:
		print("Loser")
		health = 5
