@tool
extends Panel
class_name InventoryUISlot

@export var item_visual: Sprite2D

@export var currentItemSlot: Item:
	set(new_resource):
		currentItemSlot = new_resource
		# Update the visual texture immediately inside the editor
		if !item_visual:
			return
		if currentItemSlot and currentItemSlot.icon:
			item_visual.texture = currentItemSlot.icon
		else:
			item_visual.texture = null # Clear the sprite if the resource is removed
@export var index: int

signal slot_clicked(slot)
signal slot_right_clicked(slot)

func _ready():
	item_visual = $CenterContainer/Panel/ItemDisplay # For safety, the export is for editor tool

func update(slot: Item):
	if !slot:
		item_visual.visible = false
		currentItemSlot = null
	else:
		currentItemSlot = slot
		item_visual.texture = slot.icon
		item_visual.visible = true

func take_item():
	if (currentItemSlot):
		var slot = currentItemSlot.duplicate()
		remove_item()
		
		return slot
	return null

func split_stack():
	if (currentItemSlot && currentItemSlot.count > 1):
		var smaller_half = currentItemSlot.count / 2      # Results in 2
		var larger_half = currentItemSlot.count - smaller_half # Results in 3
		currentItemSlot.count = larger_half
		var slot = currentItemSlot.duplicate()
		slot.count = smaller_half
	
		return slot
	return null

func _on_gui_input(event):
	if event is InputEventMouseButton and event.is_released() and event.button_index == MOUSE_BUTTON_LEFT:
		slot_clicked.emit(self)
	if event is InputEventMouseButton and event.is_released() and event.button_index == MOUSE_BUTTON_RIGHT:
		slot_right_clicked.emit(self)

func is_empty():
	return currentItemSlot == null

func remove_item():
	item_visual.visible = false
	currentItemSlot = null
	item_visual.texture = null
