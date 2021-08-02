extends Node

"""
	Idle.gd
	
	Creature Idle state.
"""

signal Idle
signal exit

var busy = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	print('Init Idle')

func update(delta):
	pass

func exit():
	busy = false
	pass

func is_state_busy():
	return busy
