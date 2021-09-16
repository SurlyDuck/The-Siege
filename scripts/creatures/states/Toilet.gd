extends Node

"""
	Toilet.gd
	
	Creature Toilet state.
"""

signal Toilet
signal exit

var busy = false
var k_body = null
var animator = null
var toilet = null
var inside_nav = null
var is_on_toilet = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.animator = animator
	self.toilet = k_body.get_toilet()
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	
	
	self.animator.play_animation('Walking')
	
func update(delta):
	if k_body == null: return
	
	if is_on_toilet:
		if k_body.get_bowels_level() >=99:
			k_body.set_toilet_process(false)
		return
	
	if not k_body.move_to(toilet.get_global_transform().origin,inside_nav,2.0):
		is_on_toilet = true
		k_body.set_toilet_process(true)
	

func is_state_busy():
	return busy

func exit():
	busy = false
	is_on_toilet = false
