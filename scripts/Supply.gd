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
export(int) var value = 0

func init():
	connect('consumed',self,'exit')
	
func use():
	emit_signal("consumed")

func grab():
	self.hide()

func exit():
	pass
