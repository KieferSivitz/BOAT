extends Control

@onready var ui_slots: Array = $NinePatchRect/GridContainer.get_children()
var is_open: bool = false
@export var player: SailBoat = null

signal is_opened
signal is_closed

func _ready():
	if player and player.inventory:
		player.inventory.update.connect(update_slots)
	update_slots()
	open()


func update_slots():
	if !player:
		printerr("Player not found")
		return
	for i in range(min(player.inventory.slots.size(), ui_slots.size())):
		ui_slots[i].update(player.inventory.slots[i])

func close():
	visible = false
	is_open = false
	is_closed.emit()
	
func open():
	visible = true
	is_open = true
	is_opened.emit()
