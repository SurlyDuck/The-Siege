extends Spatial

"""
	SiegeMaterial.gd
	
	Base class for all material that is or can be converted
	into siege material.

"""

var raw = false setget set_raw, is_raw
var selectable = false setget set_selectable, is_selectable
var hovering = false setget set_player_hovering, is_player_hovering
var material_name = '' setget set_name, get_name
var material_desc = '' setget set_desc_name, get_desc_name
var type = Globals.RAW_MATERIAL.NONE setget set_type, get_type
var amount = 0 setget set_amount, get_amount

func set_raw(value):
	raw = value

func is_raw():
	return raw

func set_selectable(value):
	selectable = value

func is_selectable():
	return selectable

func set_player_hovering(value):
	hovering = value

func is_player_hovering():
	return hovering

func set_name(value):
	material_name = value

func get_name():
	return material_name

func set_desc_name(value):
	material_desc = value
	pass

func get_desc_name():
	return material_desc

func set_type(value):
	type = value

func get_type():
	return type

func set_amount(value):
	amount = value

func get_amount():
	return amount
