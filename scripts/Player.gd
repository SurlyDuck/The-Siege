extends "res://scripts/Creature.gd"

"""
	Player.gd
	
	Player creature.
"""

var _outlines = {
	0:[preload("res://scenes/actors_outline/chuck/Body.tscn"),
	preload("res://scenes/actors_outline/chuck/cloth0.tscn"),
	preload("res://scenes/actors_outline/chuck/Pants.tscn"),
	preload("res://scenes/actors_outline/chuck/Shoes.tscn")]
}
var _current_outline_meshs = []

#TODO: mesh must be loaded at run-time according to ID
onready var mesh = $KinematicBody/Chuck3

export(int) var player_id = 0

var selected = false setget set_selected

func _ready():
	init(100,100,[])
	id = player_id
	load_outline()
	
func _physics_process(delta):
	pass

#load outline for all playable characters
func load_outline():
	#TODO: fix this mess
	for part in _outlines[player_id]:
		var p = mesh.get_node("Armature/Skeleton").get_node(part.instance().name)
		p.add_child(part.instance())
		
		p.get_child(0).set_skeleton_path(NodePath('..//..'))
		p.get_child(0).hide()
		_current_outline_meshs.append(p.get_child(0))
		

func set_selected(value):
	selected = value
	
	for mesh in _current_outline_meshs:
		if selected: mesh.show()
		else: mesh.hide()

func _on_AreaSelect_mouse_entered():
	set_selected(true)

func _on_AreaSelect_mouse_exited():
	set_selected(false)
