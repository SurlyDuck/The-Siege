extends Node

"""
	MeshAnimation.gd
	
	Change the animations of a mesh character.
	Managed by the current fsm state.
"""

signal animation_finished
signal animation_started

var id = 0
var animation_player
var objects_container

var active_objects = []

var animations = {
	0:{
		"Idle":"T",
		"Walking":"T",
		"Drinking":"DrinkingBottle"
	},
	
	30:{
		"Idle":"Seeking",
		"Walking":"Seeking"
	}
	
	
}

var anim_objects = {
	0:{
		"Idle":[],
		"Walking":[],
		"Drinking":['Armature/Skeleton/BottleScaled']
	},
	
	30:{
		"Idle":[],
		"Walking":[],
	}
	
}

func init(animation_player,id,objects_container):
	self.animation_player = animation_player
	self.id = id
	self.objects_container = objects_container
	
func play_animation(anim,loop=true):
	var anim_name = animations[id][anim]
	animation_player.play(anim_name)
	animation_player.get_animation(anim_name).set_loop(loop)
	
	#hide/show objects for the animation
	var objects = anim_objects[id][anim]
	if objects == []:
		for obj in active_objects:
			obj.hide()
		active_objects = []
	else:
		for obj in objects:
			var obj_node = objects_container.get_node(obj)
			active_objects.append(obj_node)
			obj_node.show()
			
	
	emit_signal("animation_started")

func get_current_animation():
	var anim_name = animation_player.get_current_animation()
	
	for anim in animations[id].keys():
		if animations[id][anim] == anim_name:
			return anim












