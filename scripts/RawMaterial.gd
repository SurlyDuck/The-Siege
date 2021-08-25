extends "res://scripts/SiegeMaterial.gd"

"""
	RawMaterial.gd
	
	Store information about raw material. Wood, Iron, glass
	etc.
"""

export(Globals.RAW_MATERIAL) var type = Globals.RAW_MATERIAL.NONE
var amount = 0

func init(amount):
	self.amount = amount
	set_raw(true)

func use(value):
	pass

func get_type():
	return type

func get_amount():
	return amount

func exit():
	pass
