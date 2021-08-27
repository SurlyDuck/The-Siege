extends Node

"""
	Needs.gd
	
	Handles the necessities of the player.
	Must be child of the player.
"""

var decrease_values = {
	'Thirsty': 1.5,
	'Hungry': 1,
	'Sleep':0.5,
	'Bowels':0.7
}

var needs = {}
#var decrease_value = 1 #TODO: change according to necessity
var game_speed = 1.0 setget set_game_speed

func init(game_speed):
	self.game_speed = game_speed
	
	for need in get_children():
		needs[need.name] = 100
		
		need.get_child(0).set_wait_time(game_speed)
		need.get_child(0).connect('timeout',self,'update_need',[need.name])

func set_game_speed(value):
	game_speed = value
	
	#update speed
	for need in get_children():
		need.get_child(0).set_wait_time(game_speed)
		need.get_child(0).start(game_speed)

func update_need(need,value=-1):
	if value == -1:
		needs[need] = needs[need] -decrease_values[need] #-decrease_value
		
		return
	
	needs[need] = value

func get_need(need):
	return needs[need]

func get_needs():
	return needs
