extends Node

"""
	Wandering.gd
	
	Creature wandering state.
"""

signal Wandering
signal exit

func init(k_body,nav_areas,target=null):
	print('Init Wandering')
	
func update(delta):
	pass
	
func exit():
	pass
