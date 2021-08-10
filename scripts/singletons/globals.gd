extends Node

"""
	globals.gd
	
	Global information that can be read anywhere in the game.
"""

var debug_mode = true


func ascending_sorter(e1,e2):
	if e1[0] < e2[0]:
		return true
	return false
