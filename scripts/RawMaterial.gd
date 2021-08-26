extends "res://scripts/SiegeMaterial.gd"

"""
	RawMaterial.gd
	
	Store information about raw material. Wood, Iron, glass
	etc.
"""

export(Globals.RAW_MATERIAL) var material_type = Globals.RAW_MATERIAL.NONE
export(String) var raw_name = ''
export(String) var raw_desc_name = ''

func init(amount):
	self.amount = amount
	self.type = material_type
	set_name(raw_name)
	set_desc_name(raw_desc_name)
	set_raw(true)

func use(value):
	var use_amount = clamp(value,0,self.amount)
	self.amount -= use_amount
	
	if self.amount <= 0:
		print('used all raw')
		queue_free()
	
	return use_amount

func get_type():
	return type

func get_amount():
	return amount

func exit():
	pass
