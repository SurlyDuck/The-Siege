extends Node

"""
	Attacking.gd
	
	Creature Attacking state.
"""

signal Attacking
signal exit

var busy = false
var player = null
var k_body = null
var inside_nav = null
var outside_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.player = k_body.get_closest_player()
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.outside_nav = nav_areas.get_node('OutsideNavigation/PathfindingNode')
	
	animator.play_animation('Walking')
	
func update(delta):
	if player == null: return
	
	var player_i = player.get_global_transform().origin
	
	if not k_body.move_to(player_i,inside_nav):
		k_body.attack_player(player)
		busy = true
		return
	
	busy = false
	
func is_state_busy():
	return busy

func exit():
	busy = false
	player = null
