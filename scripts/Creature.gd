extends Spatial

"""
	Creature.gd
	
	Base class for all game actors, playable or not.
"""

enum WEAPONS {
	MELEE,
	COLT
}

var weapons = []
var health = 100
var speed = 100

func init(health,speed,weapons):
	pass



func exit():
	pass
