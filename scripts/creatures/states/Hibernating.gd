extends Node

"""
	Hibernating.gd
	
	Creature Hibernating state.
"""

signal Hibernating
signal exit

var busy = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	k_body.get_node('Mesh/Armature/Skeleton').physical_bones_start_simulation()

func update(delta):
	pass

func is_state_busy():
	return busy

func exit():
	busy = false
	pass
