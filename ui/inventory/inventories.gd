extends Control
class_name inventories

@onready var main_inventory = $InventoryUI
@onready var itemInHandSlot = $ItemInHandSlot


func _physics_process(delta):
	update_held_item_position()

func _ready():
	visible = true
	for i in main_inventory.ui_slots.size():
		main_inventory.ui_slots[i].index = i
		main_inventory.ui_slots[i].slot_clicked.connect(slot_clicked)
		main_inventory.ui_slots[i].slot_right_clicked.connect(slot_right_clicked)

func slot_clicked(ui_slot):
	if (itemInHandSlot.is_empty()):
		if !ui_slot.is_empty():
			take_item_from_slot(ui_slot)
	elif(ui_slot.is_empty()):
		place_held_item_in_slot(ui_slot)
	else:
		swap_items(ui_slot)
	update_held_item_position()
	
func slot_right_clicked(ui_slot):
	if (itemInHandSlot.is_empty()):
		var item = main_inventory.ui_slots[ui_slot.index].split_stack()
		itemInHandSlot.update(item)
		main_inventory.update_slots()
			

func place_held_item_in_slot(ui_slot):
	ui_slot.update(itemInHandSlot.take_item())
	main_inventory.player.inventory.insert_at(ui_slot.currentItemSlot, ui_slot.index)
	main_inventory.update_slots()

func take_item_from_slot(ui_slot):
	var item = main_inventory.ui_slots[ui_slot.index].take_item()
	itemInHandSlot.update(item)
	main_inventory.player.inventory.remove_item(ui_slot.index)
	main_inventory.update_slots()

func swap_items(ui_slot):
	var check_item = main_inventory.player.inventory.get_item_at_location(ui_slot.index)
	if (check_item && itemInHandSlot.currentItemSlot.item_type == check_item.item_type):
		main_inventory.player.inventory.increase_item_quantity(ui_slot.index, itemInHandSlot.currentItemSlot.count)
		itemInHandSlot.take_item()
		main_inventory.update_slots()
	else:
		var tmp = itemInHandSlot.take_item()
		itemInHandSlot.update(ui_slot.take_item())
		main_inventory.player.inventory.remove_item(ui_slot.index)
		ui_slot.update(tmp)
		main_inventory.player.inventory.insert_at(ui_slot.currentItemSlot, ui_slot.index)
		main_inventory.update_slots()

func update_held_item_position():
	if !itemInHandSlot: return
	# Center the (possibly UI-scaled) 16px slot on the cursor; the offset is in
	# layer coords, so it must grow with the slot's scale.
	var slot_scale: float = itemInHandSlot.scale.x
	var centering := Vector2(8, 8) * slot_scale
	itemInHandSlot.global_position = get_global_mouse_position() - centering

func _on_options_menu_loading_game():
	main_inventory.update_slots()
