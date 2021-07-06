extends Node

"""
	Needs.gd
	
	Handles the necessities of the player.
	Must be child of the player.
"""


var needs = {}
var decrease_value = 1 #change with the game speed

func init():
	for need in get_children():
		needs[need.name] = 100
		
		need.get_child(0).connect('timeout',self,'update_need',[need.name])

func update_need(need,value=-1):
	if value == -1:
		needs[need] = needs[need] -decrease_value
		
		return
	
	needs[need] = value

func get_need(need):
	return needs[need]

func get_needs():
	return needs
