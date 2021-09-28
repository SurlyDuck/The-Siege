extends KinematicBody

"""
	Creature.gd
	
	Base class for all game actors, playable or not.
"""

var BODY_PARTS_DAMAGE = {
	'HEAD':100.0,
	'TORSO':40.0,
	'L_LEG':10.0,
	'R_LEG':10.0,
	'L_ARM':10.0,
	'R_ARM':10.0
}

const WEAPONS = ["Armature/Skeleton/colt"]
const OBJECTS = ["Armature/Skeleton/BottleScaled","Armature/Skeleton/Bread"]

var _target = Vector3.ZERO
var _path = []
var navigation_areas = null
var health = 100
var speed = 100
var id = 0
var p_hovering = false setget , is_player_hovering
var _selectable = true setget , is_selectable
var inside = false setget set_inside, is_inside
var selected = false
var k_body

func initialize(health,speed,k_body):
	self.speed = speed
	self.k_body = k_body

func is_selectable():
	return _selectable

func is_player_hovering():
	return p_hovering

func hide_weapons_mesh(mesh):
	for obj in WEAPONS:
		mesh.get_node(obj).hide()

func show_weapons_mesh(mesh):
	for obj in WEAPONS:
		mesh.get_node(obj).show()

func show_objects_mesh(mesh):
	for obj in OBJECTS:
		mesh.get_node(obj).show()

func hide_objects_mesh(mesh):
	for obj in OBJECTS:
		mesh.get_node(obj).hide()

#move kbody to a given position using a navigation node.
#returns false when is already too close to the position.
#returns true if can move.
func move_to(to,nav,threshold=0.5):
	var navigation_area = nav
	
	var i_pos = k_body.get_global_transform().origin
	var n_pos = to
	
	if i_pos.distance_to(n_pos) <= threshold:
		reset_path()
		return false
	
	if _target == Vector3.ZERO:
		_target = navigation_area.get_closest_point(n_pos)
		_path = navigation_area.get_simple_path(i_pos,_target)
	
	if _path.size() <= 1:
		reset_path() 
		return false
	
	var dir = _path[1] - i_pos
	k_body.look_at(i_pos+dir.normalized(),Vector3.UP)
	k_body.move_and_slide(dir.normalized() * speed)
	
	if _target.distance_to(i_pos) < threshold:
		_target = Vector3.ZERO
	if _path[1].distance_to(i_pos) < threshold:
		_path.remove(1)
	
	return true
	
func reset_path():
	_path = []
	_target = Vector3.ZERO

func set_inside(value):
	inside = value

func is_inside():
	return inside

func do_random_damage(damage_base,creature,accuracy=1.0):
	#TODO: use accuracy to determine body part damage
	#TODO: use damage_base
	creature.health -= BODY_PARTS_DAMAGE['HEAD']
	

func is_dead():
	return health <= 0

func exit():
	pass











