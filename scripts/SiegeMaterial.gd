extends Spatial

"""
	SiegeMaterial.gd
	
	Base class for all material that is or can be converted
	into siege material.

"""

var raw = false setget set_raw, is_raw
var selectable = false setget set_selectable, is_selectable
var hovering = false setget set_player_hovering, is_player_hovering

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








