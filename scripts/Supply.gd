extends Spatial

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

func init():
	connect('consumed',self,'exit')
	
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

func grab():
	self.hide()

func exit():
	print('exit?')
	call_deferred('free')
	pass
