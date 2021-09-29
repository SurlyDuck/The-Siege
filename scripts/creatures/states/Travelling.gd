extends Node

"""
	Travelling.gd
	
	Creature Travelling state.
"""

signal Travelling
signal exit

var busy = false
var on_travel = false
var k_body = null
var exit_point = null
var global_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.global_nav = nav_areas.get_node('GlobalNavigation/PathfindingNode')
	
	exit_point = k_body.get_exit_points().get_children()[0].get_global_transform().origin

func update(delta):
	if k_body == null or on_travel: return
	
	if not k_body.move_to(exit_point,global_nav):
		on_travel = true
		busy = true
		k_body.set_travel_process(true)
	
	pass

func is_state_busy():
	return busy

func exit():
	busy = false
	on_travel = false
