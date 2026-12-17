extends Area2D

var speed: float = 100
var velocity: Vector2 = Vector2.RIGHT


func _ready():
	area_entered.connect(_on_collision)

	var player = get_tree().get_first_node_in_group("player")
	if player:
		velocity = (player.global_position - global_position).normalized()
	rotation = velocity.angle()


func _process(delta: float):
	position += speed * velocity * delta

func _on_collision(body):
	queue_free()
