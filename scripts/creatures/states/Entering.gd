extends Node

"""
	Entering.gd
	
	Creature Entering state.
"""

signal Entering
signal exit

var busy = false
var closest = Vector3.ZERO
var k_body = null
var inside_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	busy = true #busy till he's inside
	
	var i_pos = k_body.get_global_transform().origin
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.closest = k_body.get_closest_point_inside(i_pos)
	self.k_body = k_body
	
	animator.play_animation("Walking")
	
func update(delta):
	if closest == Vector3.ZERO: return
	
	if not k_body.move_to(closest,inside_nav):
		closest = Vector3.ZERO
		busy = false

func is_state_busy():
	return busy

func exit():
	busy = false
	closest = Vector3.ZERO
