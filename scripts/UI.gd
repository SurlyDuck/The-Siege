extends Control

"""
	UI.gd
	
	Manage all the UI and GUI in game.
"""

onready var _needs_panel = $World/Info/Needs

var updt_funcs = {}

func init():
	set_process(false)

#update elements of the ui in  real time
func _process(delta):
	if updt_funcs.empty():
		set_process(false)
		return
	
	for f in updt_funcs.keys():
		f.call_funcv(updt_funcs[f])
	

#load a panel with all the player's needs
func show_player_needs_panel(player,updt=true):
	if updt == true and _needs_panel.is_visible():
		hide_all_panels()
		
		#TODO: need to clear only this function on updt_funcs
		#otherwise it will mess with other panels. This can 
		#only be done with Godot 3.3
		return
		
	_needs_panel.show()
	
	var needs = player.get_all_needs()
	var n_txt = _needs_panel.get_node("Panel/Text")
	
	n_txt.clear()
	for need in needs:
		n_txt.add_text(str(need) + ': ' + str(needs[need]) + '\n\n')
	
	if updt:
		set_process(true)
		updt_funcs[funcref(self,'show_player_needs_panel')] = [player,false]
	
func hide_all_panels():
	_needs_panel.hide()
	updt_funcs.clear()
