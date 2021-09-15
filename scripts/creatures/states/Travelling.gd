extends Node

"""
	Travelling.gd
	
	Creature Travelling state.
"""

signal Travelling
signal exit

var busy = false
var k_body = null
var exit_point = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	
	exit_point = k_body.get_exit_points().get_children()[0]

func update(delta):
	if k_body == null: return
	
	
	
	pass

func is_state_busy():
	return busy

func exit():
	busy = false
	pass
