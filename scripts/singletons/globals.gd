extends Node

"""
	globals.gd
	
	Global information that can be read anywhere in the game.
	All game settings are here.
"""

var night_time = 1140
var dawn_time = 390
var debug_mode = true

enum RAW_MATERIAL {
	WOOD,
	IRON,
	GLASS,
	NONE
}

enum ORDERS{
	DESTROY,
	MOVE,
	BUILD_BARRICADE,
	TRAVEL
}

func ascending_sorter(e1,e2):
	if e1[0] < e2[0]:
		return true
	return false
