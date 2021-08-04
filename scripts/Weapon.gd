extends Spatial

"""
	Weapon.gd
	
	Data of a given weapon is stored here.
"""

signal grabbed

enum TYPE{
	MELEE,
	RANGED
}

export(TYPE) var weapon_type = TYPE.RANGED
export(String) var mesh_name = "colt"
export(float) var damage = 10.0

func init():
	pass
