extends Area2D

@export var tower_projectile: PackedScene
@export var range = 300


func _ready():
	$Timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout():
	var player = get_tree().get_first_node_in_group("player")
	var projectile = tower_projectile.instantiate()

	if global_position.distance_to(player.global_position) < range:
		add_child(projectile)
