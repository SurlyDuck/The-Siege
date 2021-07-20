extends Node

"""
	Idle.gd
	
	Creature Idle state.
"""

signal Idle
signal exit

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator):
	print('Init Idle')

func update(delta):
	pass

func exit():
	pass
