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
var closest_zombie = null
var closest_zombie_pos = Vector3.ZERO
var k_body = null
var shooting_windows = false
var shooting_inside_zombie = false
var inside_nav = null
var outside_nav = null
var animator = null
var has_target = false

const WINDOW_SHOOTING_DIS = 1.0
const MIN_SHOOTING_DIS = 10.0

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.outside_nav = nav_areas.get_node('OutsideNavigation/PathfindingNode')
	self.animator = animator
	
	animator.play_animation('Walking')
	
	get_target()
	
func update(delta):
	if k_body == null: return
	if shooting_windows or shooting_inside_zombie:
		check_target()
	
	if shooting_windows and not has_target:
		if not k_body.move_to(closest_window_pos,inside_nav,WINDOW_SHOOTING_DIS):
			animator.play_animation('Shooting')
			animator.set_special_frame(0.6)
			animator.connect('special_frame',k_body,'shoot_through_window')
			has_target = true
			k_body.look_at(outside_nav.get_closest_point(closest_window_pos),Vector3.UP)
			
	elif shooting_inside_zombie and not has_target:
		if k_body.is_zombie_visible(closest_zombie,false):
			animator.play_animation('Shooting')
			animator.set_special_frame(0.6)
			animator.connect('special_frame',k_body,'shoot_zombie',[closest_zombie])
			has_target = true
			k_body.look_at(closest_zombie_pos,Vector3.UP)
		else: 
			k_body.move_to(closest_zombie_pos,inside_nav,2.0)
	
func get_target():
	if not k_body.are_zombies_in_the_house():
		closest_window = k_body.get_closest_besieged_window()
		closest_window_pos = inside_nav.get_closest_point(closest_window.get_global_transform().origin)
		shooting_windows = true
	elif k_body.are_zombies_in_the_house():
		closest_zombie = k_body.get_closest_zombie_to(k_body.get_global_transform(),true)
		closest_zombie_pos = inside_nav.get_closest_point(closest_zombie.get_global_transform().origin)
		shooting_inside_zombie = true
		shooting_windows = false
		
func check_target():
	if shooting_windows:
		var closest_window_temp = k_body.get_closest_besieged_window()
		if closest_window_temp is Array:
			reset_target()
			get_target()
			return
			
		if closest_window_temp != closest_window:
			reset_target()
			get_target()
	elif shooting_inside_zombie:
		if closest_zombie.is_dead():
			reset_target()
			get_target()

func reset_target():
	animator.reset_special_frame()
	if animator.is_connected('special_frame',k_body,'shoot_through_window'):
		animator.disconnect('special_frame',k_body,'shoot_through_window')
	if animator.is_connected('special_frame',k_body,'shoot_zombie'):
		animator.disconnect('special_frame',k_body,'shoot_zombie')
	
	shooting_inside_zombie = false
	shooting_windows = false
	has_target = false
	
func is_state_busy():
	return busy

func exit():
	busy = false
	closest_window = null
	closest_zombie = null
	shooting_windows = false
	shooting_inside_zombie = false
	has_target = false
	closest_window_pos = Vector3.ZERO
	closest_zombie_pos = Vector3.ZERO
	
	animator.reset_special_frame() #always reset or it will keep emmiting signals
	
	if animator.is_connected('special_frame',k_body,'shoot_through_window'):
		animator.disconnect('special_frame',k_body,'shoot_through_window')
	







