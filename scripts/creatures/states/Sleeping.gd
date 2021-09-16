extends Node

"""
	Sleeping.gd
	
	Creature Sleeping state.
"""

signal Sleeping
signal exit

var busy = false
var k_body= null
var bed = null
var inside_nav = null
var is_on_bed = false

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.bed = k_body.get_bed()
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	
	animator.play_animation('Walking')
	
func update(delta):
	if bed == null :return
	
	if is_on_bed:
		if k_body.get_sleep_level() >= 99:
			k_body.set_sleep_process(false)
		return
	
	if not k_body.move_to(bed.get_global_transform().origin,inside_nav,3.5):
		is_on_bed = true
		k_body.set_sleep_process(true)
	
func is_state_busy():
	return busy

func exit():
	busy = false
	is_on_bed = false
	bed = null
