extends Area

"""
	AreaDetection.gd
	
	Used to change parameters of objects entering and leaving 3d Areas.
"""

export(bool) var inside = false

func _on_body_entered(body):
	if body.is_in_group('Playable'):
		body.set_inside(inside)

func _on_body_exited(body):
	if body.is_in_group('Playable'):
		body.set_inside(!inside)
	
func _on_area_entered(area):
	if area.get_parent().is_in_group('NPC'):
		area.get_parent().set_inside(inside)

func _on_area_exited(area):
	if area.get_parent().is_in_group('NPC'):
		area.get_parent().set_inside(!inside)
