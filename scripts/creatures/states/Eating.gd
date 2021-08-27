extends Node

"""
	Eating.gd
	
	Creature Eating state.
"""

signal Eating
signal exit

var busy = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	print('Init Eating')

func update(delta):
	pass

func is_state_busy():
	return busy

func exit():
	busy = false
