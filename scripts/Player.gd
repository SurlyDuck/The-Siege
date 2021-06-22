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

func _ready():
	init(100,100,[])
	id = player_id
	load_outline()
	
func _physics_process(delta):
	print(selected)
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
		

func show_outline():
	for mesh in _current_outline_meshs: mesh.show()
	p_hovering = true

func hide_outline():
	for mesh in _current_outline_meshs: mesh.hide()
	p_hovering = false

func _on_AreaSelect_mouse_entered():
	show_outline()

func _on_AreaSelect_mouse_exited():
	hide_outline()
