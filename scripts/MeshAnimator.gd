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

var animations = {
	0:{
		"Idle":"T",
		"Walking":"T",
		"Drinking":"DrinkingBottle"
	}
	
}

func init(animation_player,id):
	self.animation_player = animation_player
	self.id = id
	
func play_animation(anim,loop=true):
	var anim_name = animations[id][anim]
	animation_player.play(anim_name)
	
	animation_player.get_animation(anim_name).set_loop(loop)
	
	emit_signal("animation_started")

func get_current_animation():
	var anim_name = animation_player.get_current_animation()
	
	for anim in animations[id].keys():
		if animations[id][anim] == anim_name:
			return anim












