@tool
extends Area2D
const directions = {
    "up": Vector2.UP,
    "down": Vector2.DOWN,
    "left": Vector2.LEFT,
    "right": Vector2.RIGHT,
}

@export_enum("up", "down", "left", "right") var direction: String = "right":
    set(value):
        direction = value
        _update_properties()

func _ready():
    pass

func _update_properties():
    $Sprite2D.rotation = directions[direction].angle()
    gravity_direction = directions[direction]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
    pass

func _on_body_entered(_body):
    pass
