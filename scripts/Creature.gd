extends KinematicBody

"""
	Creature.gd
	
	Base class for all game actors, playable or not.
"""

const WEAPONS = ["Melee","Colt"]
const OBJECTS = ["Armature/Skeleton/BottleScaled"]

var weapons = []
var navigation_areas = null
var health = 100
var speed = 100
var id = 0
var p_hovering = false setget , is_player_hovering
var _selectable = true setget , is_selectable
var selected = false

func initialize(health,speed,weapons):
	self.speed = speed
	pass

func is_selectable():
	return _selectable

func is_player_hovering():
	return p_hovering

func hide_weapons_mesh(mesh):
	for obj in mesh.get_children():
		if WEAPONS.find(obj.name) != -1:
			obj.hide()

func show_weapons_mesh(mesh):
	for obj in mesh.get_children():
		if WEAPONS.find(obj.name) != -1:
			obj.show()

func show_objects_mesh(mesh):
	for obj in OBJECTS:
		mesh.get_node(obj).show()

func hide_objects_mesh(mesh):
	for obj in OBJECTS:
		mesh.get_node(obj).hide()

func exit():
	pass
