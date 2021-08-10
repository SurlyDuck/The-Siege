extends Node

"""
	Shooting.gd
	
	Creature Shooting state.
"""

signal Shooting
signal exit

var busy = false
var closest_window = null
var closest_window_pos = Vector3.ZERO
var k_body = null
var shooting_windows = false
var inside_nav = null
var animator = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	self.animator = animator
	
	if not k_body.are_zombies_in_the_house():
		closest_window = k_body.get_closest_besieged_window()
		closest_window_pos = closest_window.get_global_transform().origin
		shooting_windows = true
	
	animator.play_animation('Walking')
		
func update(delta):
	if k_body == null: return
	
	if shooting_windows:
		if not k_body.move_to(closest_window_pos,inside_nav,3):
			animator.play_animation('Shooting')
	

func is_state_busy():
	return busy

func exit():
	busy = false
	closest_window = null
	shooting_windows = false
	closest_window_pos = Vector3.ZERO









