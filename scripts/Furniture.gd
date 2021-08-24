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

func init():
	destruction_node = get_child(0).get_child(0)
	
	set_selectable(can_select)
	#set_object_name(furniture_name)
	
	if is_selectable():
		detection_area = get_node(detection_area)
		detection_area.connect("mouse_entered",self,'_on_mouse_entered')
		detection_area.connect("mouse_exited",self,'_on_mouse_exited')
	
func destroy():
	destruction_node.destroy()
	set_raw(true)
	
	detection_area.disconnect("mouse_entered",self,'_on_mouse_entered')
	detection_area.disconnect("mouse_exited",self,'_on_mouse_exited')

func get_name():
	return furniture_name

func get_desc():
	return furniture_desc

func get_material_type():
	return material_type

func get_amount():
	return material_amount

func _on_mouse_entered():
	set_player_hovering(true)
	pass

func _on_mouse_exited():
	set_player_hovering(false)





