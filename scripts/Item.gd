extends Spatial

"""
	Item.gd
	
	Base class for all items. e.g supplies, weapons etc.
"""

var desc = ''
var desc_name = ''

func get_desc():
	pass

func get_desc_name():
	return desc_name

func grab():
	self.hide()
