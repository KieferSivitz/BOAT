extends Node2D

func _process(_delta: float) -> void:
	position_wind_particle()

func _physics_process(_delta: float) -> void:
	print("Wind zone gravity: ", $World/WindZone.get_gravity_direction())

func position_wind_particle() -> void:
	var view_rect = get_viewport_rect()
	var view_point = Vector2(randf_range(0.0, view_rect.size.x), randf_range(0.0, view_rect.size.y))
	var wind_point = view_point * get_viewport().get_canvas_transform().affine_inverse()
	$WindEffect.set_position(wind_point)
	$WindEffect.set_direction(Vector2(0, 100).normalized())
