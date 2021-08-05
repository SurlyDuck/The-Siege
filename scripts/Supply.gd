extends "res://scripts/Item.gd"

"""
	Supply.gd
	
	Script for all supplies in game.
"""

signal consumed

enum type {
	WATER = 0,
	FOOD = 1,
	FUN = 2
}

export(type) var supply_type = 0
export(float) var price = 0.0
export(int) var amount = 0
export(String) var supply_name = ''

func init():
	connect('consumed',self,'exit')
	desc_name = supply_name
	
func use(value):
	if value < amount:
		amount -= value
		return value
	else:
		emit_signal("consumed")
		return amount
	

func get_type():
	return supply_type

func get_amount():
	return amount

func exit():
	call_deferred('free')
	pass
