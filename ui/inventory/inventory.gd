extends Resource
class_name Inventory

signal update
signal selection_changed(index: int)

@export var slots: Array[Item] = []

var selected_index: int = 0

func slot_count() -> int:
	return slots.size()

func select_slot(index: int) -> void:
	if slots.is_empty():
		return
	var clamped := clampi(index, 0, slots.size() - 1)
	if clamped == selected_index:
		return
	selected_index = clamped
	selection_changed.emit(selected_index)

func insert(item: Item):
	if (item == null):
		return
	var itemSlots = slots.filter(func(slot): return (slot && slot.item_type == item.item_type))
	if !itemSlots.is_empty(): # Already holding some of this item
		update.emit()
		itemSlots[0].increase_count(item.count)
	else: # New item
		var emptySlots = slots.filter(func(slot): return (slot == null))
		if !emptySlots.is_empty():
			var slot_index = slots.find(emptySlots[0])
			slots[slot_index] = item
			update.emit()
		else:
			print("Inventory Full")

func insert_at(slot: Item, location: int):
	if location >= len(slots): return
	if slots[location] != null:
		print("can't insert to occupied inventory slot")
		return
	slots[location] = slot
	update.emit()

func remove_item(index: int):
	if index < 0 or index >= slots.size():
		return
	slots[index] = null
	update.emit()
	
func increase_item_quantity(location: int, count: int):
	slots[location].increase_count(count)
	
func remove_one_item(index: int):
	if (len(slots) > index and slots[index]):
		if (slots[index].count == 1):
			slots[index] = null
		else:
			slots[index].count -= 1
		update.emit()


func has_item(item_query: ItemsList.ITEMS_ENUM) -> bool:
	var item_found = false
	for item in slots:
		if (item and item.item_type == item_query):
			item_found = true
			
	
	return item_found

func get_item_count(item_query: ItemsList.ITEMS_ENUM) -> int:
	var count = 0
	for item in slots:
		if (item and item.item_type == item_query):
			count += item.count
			
	
	return count
	
func get_item_at_location(location: int):
	if len(slots) > location and slots[location]:
		return slots[location]
	return null

func reset():
	var my_size = slots.size()
	slots.clear()
	slots.resize(my_size)
	select_slot(selected_index)
	update.emit()
	
func empty_all_slots():
	for i in range(len(slots)):
		if slots[i]:
			remove_item(i)
	update.emit()
