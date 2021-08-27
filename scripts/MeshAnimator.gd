extends Node

"""
	MeshAnimation.gd
	
	Change the animations of a mesh character.
	Managed by the current fsm state.
"""

signal animation_finished
signal animation_started
signal special_frame

var id = 0
var animation_player
var objects_container
var current_frame = -1
var _special_frame = -1 setget set_special_frame
var used_special_frame = false

var active_objects = []

var animations = {
	0:{
		"Idle":"T",
		"Walking":"T",
		"Drinking":"DrinkingBottle",
		"Shooting":"PistolAiming",
		"Eating":"EatingBread"
	},
	
	30:{
		"Idle":"T",
		"Walking":"Seeking",
		"Breaking":"Breaking2"
	}
	
	
}

var anim_objects = {
	0:{
		"Idle":[],
		"Walking":[],
		"Drinking":['Armature/Skeleton/BottleScaled'],
		"Shooting":['Armature/Skeleton/colt'],
		"Eating":['Armature/Skeleton/Bread']
	},
	
	30:{
		"Idle":[],
		"Walking":[],
		"Breaking":[]
	}
	
}

func init(animation_player,id,objects_container):
	self.animation_player = animation_player
	self.id = id
	self.objects_container = objects_container
	

#process current animation frame and detects special frames.
func _process(delta):
	if animation_player == null: return
	if animation_player.get_current_animation() == '': return
	
	current_frame = animation_player.get_current_animation_position()
	
	if _special_frame != -1 and current_frame >= _special_frame and not used_special_frame:
		used_special_frame = true
		emit_signal("special_frame")
	
	if  _special_frame != -1 and current_frame < _special_frame:
		used_special_frame = false

func play_animation(anim,loop=true):
	var anim_name = animations[id][anim]
	animation_player.stop(true)
		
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

func get_current_animation_frame():
	return current_frame

func set_special_frame(value):
	_special_frame = value

func reset_special_frame():
	_special_frame = -1
