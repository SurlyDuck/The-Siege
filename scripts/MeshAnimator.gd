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
	
func play_animation(anim):
	var anim_name = animations[id][anim]
	animation_player.play(anim_name)
	
	emit_signal("animation_started")




