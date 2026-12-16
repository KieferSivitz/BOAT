extends Node2D
class_name BoatVisuals

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animationState = animation_tree.get("parameters/playback")
@export var sprite: Sprite2D

func _ready():
	animationState.travel("Rotate")

func update_dir(velocity):
	global_rotation = 0.0
	var dir = velocity.normalized() if velocity.length_squared() > 0.001 else Vector2.UP
	animation_tree.set("parameters/Rotate/blend_position", dir)

func take_damage() -> void:
	var delay = 0.5
	var cycles = 3
	for i in range(cycles):
		sprite.material.set_shader_parameter("active", true)
		await get_tree().create_timer(delay).timeout
		
		sprite.material.set_shader_parameter("active", false)
		await get_tree().create_timer(delay).timeout
