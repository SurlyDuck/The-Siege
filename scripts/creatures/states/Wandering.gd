extends Node

"""
	Wandering.gd
	
	Creature wandering state.
"""

signal Wandering
signal exit

var busy = false
var k_body
var nav_areas
var speed
var target = Vector3.ZERO
var path = []
var inside_nav
var outside_nav
var current_nav
var animator

func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.nav_areas = nav_areas
	self.speed = speed
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	self.outside_nav = nav_areas.get_node('OutsideNavigation')
	
	match creature_type:
		creatures_enum.Player:
			current_nav = inside_nav
		creatures_enum.Zombie:
			current_nav = outside_nav
	
	animator.play_animation('Walking')
	
func update(delta):
	if target == Vector3.ZERO:
		var i_pos = k_body.get_global_transform().origin
		var radius = Vector3(rand_range(-10,10),0,rand_range(-10,10))
		var n_pos = Vector3(i_pos.x*radius.x,i_pos.y,i_pos.z*radius.z)
		
		target = current_nav.get_closest_point(n_pos)
		
	if not k_body.move_to(target,current_nav):
		target = Vector3.ZERO
	
func is_state_busy():
	return busy

func exit():
	target = Vector3.ZERO
	k_body.reset_path()
	path = []
	busy = false
