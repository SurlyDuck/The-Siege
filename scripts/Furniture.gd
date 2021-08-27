extends "res://scripts/SiegeMaterial.gd"

"""
	Furniture.gd
	
	Handles all furniture. 
	Can convert it to siege raw material.
"""

export(Globals.RAW_MATERIAL) var material_type = Globals.RAW_MATERIAL.WOOD
export(int) var material_amount = 0
export(String) var furniture_name = ''
export(String) var furniture_desc = ''
export(bool) var can_select = false
export(NodePath) var detection_area = '..'

onready var destruction_node = null
var shard_container = null

func init():
	set_selectable(can_select)
	set_name(furniture_name)
	set_desc_name(furniture_desc)
	set_type(material_type)
	set_amount(material_amount)
	
	if is_selectable():
		shard_container = $Shards
		destruction_node = get_child(0).get_child(0)
		detection_area = get_node(detection_area)
		detection_area.connect("mouse_entered",self,'_on_mouse_entered')
		detection_area.connect("mouse_exited",self,'_on_mouse_exited')
	
func destroy():
	destruction_node.destroy()
	set_raw(true)
	
	detection_area.disconnect("mouse_entered",self,'_on_mouse_entered')
	detection_area.disconnect("mouse_exited",self,'_on_mouse_exited')

func take_amount(amount):
	if not is_raw(): return null
	
	var temp_amount = self.amount
	var take_amount = clamp(amount,0,self.amount)
	
	#get parts of the furniture as raw material
	self.amount -= take_amount
	var raw_node = null
	
	match material_type:
		Globals.RAW_MATERIAL.WOOD:
			raw_node = preload('res://scenes/RawWood.tscn').instance()
	
	raw_node.init(take_amount)
	
	#remove visual shards
	var weight = ((-self.amount + temp_amount) * 100) / temp_amount
	weight /= 100.0
	
	var n = lerp(0,shard_container.get_child(0).get_child_count(),weight)
	#print(round(n))
	for shard in range(round(n)):
		shard_container.get_child(0).get_children()[shard].queue_free()
	
	if self.amount == 0:
		queue_free()
	
	return raw_node

func _on_mouse_entered():
	set_player_hovering(true)
	pass

func _on_mouse_exited():
	set_player_hovering(false)





