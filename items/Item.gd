@tool
extends Resource
class_name Item

@export var count: int = 1
@export var max_count: int = 9999 
@export var item_name: String
@export var item_type: ItemsList.ITEMS_ENUM

@export_group("Properties")
@export var weight: int = 20

@export_group("Sprites")
@export var icon: Texture2D
@export var alt_icon: Texture2D



func _to_string() -> String:
	return item_name


func on_use():
	return false

func increase_count(new_items_count):
	var new_count = new_items_count + count
	count = clamp(new_count, 0, max_count)
