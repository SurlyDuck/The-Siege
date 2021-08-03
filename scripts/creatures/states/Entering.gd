extends Node

"""
	Entering.gd
	
	Creature Entering state.
"""

signal Idle
signal exit

var busy = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	print('Init Entering')

func update(delta):
	pass

func exit():
	busy = false
	pass

func is_state_busy():
	return busy
