@tool
extends Control

var mouse_wait := 0.8
var key := randi()
var offset = 32

var _item : Item
var _label : String
var _body : String
var _bonus : String
@onready var label_node = $MarginContainer/Label

func _ready():
	self.hide()

func addMouseOver(node: Node, item):
	update_mouseover_text(item)
	if node.mouse_entered.is_connected(on_mouse_entered):
		node.mouse_entered.disconnect(on_mouse_entered)
	node.mouse_entered.connect(on_mouse_entered)
	if node.mouse_exited.is_connected(on_mouse_exited):
		node.mouse_exited.disconnect(on_mouse_exited)
	node.mouse_exited.connect(on_mouse_exited)

func on_mouse_entered():
	self.showMouseOver()

func on_mouse_exited():
	self.hideMouseOver()

func update_mouseover_text(item: Item):
	if Engine.is_editor_hint(): return
	if !item: return
	_item = item
	_label = item.item_name

func showMouseOver():
	if Engine.is_editor_hint(): return
	if !_item: return
	var tmp = key
	await get_tree().create_timer(mouse_wait).timeout
	if tmp != key:
		return
	var label_partial = "" if _label.length() == 0 else "%s" % _label
	var body_partial = "" if _body.length() == 0 else "\n%s" % _body
	var bonus_partial = "" if _bonus.length() == 0 else "\n%s" % _bonus
	label_node.text = "%s%s%s" % [label_partial, body_partial, bonus_partial]
	
	# Returns the exact target size the panel will expand/shrink to
	self.notification(PanelContainer.NOTIFICATION_SORT_CHILDREN) 
	var actual_size = self.get_combined_minimum_size()

	var pos: Vector2 = get_global_mouse_position()
	pos.x += 0
	pos.y -= actual_size.y
	global_position = pos
	self.show()
	
func hideMouseOver():
	key = randi()
	self.hide()
