extends Node2D

func _process(_delta: float) -> void:
	var boat = $SailBoat
	var heading: Vector2 = boat.get_heading()
	var anchored: bool = boat.is_anchored()
	var sail_vector: Vector2 = boat.get_velocity()
	var wind_vector: Vector2 = boat.wind_velocity
	var health = boat.health

	$CanvasLayer/DebugGUI/Heading.set_text("Heading: %v" % heading)
	$CanvasLayer/DebugGUI/SailVector.set_text("Sail: %s" % sail_vector.length())
	$CanvasLayer/DebugGUI/WindVector.set_text("Wind: %v" % wind_vector)
	$CanvasLayer/DebugGUI/Anchored.set_text("Anchored: %s" % anchored)
	$CanvasLayer/DebugGUI/Health.set_text("Health: %s" % health)
