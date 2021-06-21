extends "res://scripts/Creature.gd"

"""
	Player.gd
	
	Player creature.
"""

var outlines = {
	0:[preload("res://scenes/actors_outline/chuck/Body.tscn"),
	preload("res://scenes/actors_outline/chuck/cloth0.tscn"),
	preload("res://scenes/actors_outline/chuck/Pants.tscn"),
	preload("res://scenes/actors_outline/chuck/Shoes.tscn")]
}

onready var mesh = $KinematicBody/Chuck3

export var player_id = 0

func _ready():
	init(100,100,[])
	id = player_id
	load_outline()

func _physics_process(delta):
	pass

#load outline for all playable characters
func load_outline():
	#TODO: fix this mess
	for part in outlines[player_id]:
		var p = mesh.get_node("Armature/Skeleton").get_node(part.instance().name)
		p.add_child(part.instance())
		
		p.get_child(0).set_skeleton_path(NodePath('..//..'))
		p.get_child(0).hide()
		
