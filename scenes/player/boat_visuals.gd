extends Node2D
class_name BoatVisuals

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animationState = animation_tree.get("parameters/playback")

func _ready():
    animationState.travel("Rotate")

func update_dir(velocity):
    global_rotation = 0.0
    var dir = velocity.normalized() if velocity.length_squared() > 0.001 else Vector2.UP
    animation_tree.set("parameters/Rotate/blend_position", dir)
