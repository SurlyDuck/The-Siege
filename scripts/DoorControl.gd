extends Spatial

"""
	DoorControl.gd
	
	Children of all doors. Open and close doors and store
	information about it.
"""

export(int) var health = 100
export(int) var x_rotation = 0
export(int) var y_rotation = 0
export(int) var z_rotation = 0

export(NodePath) var opened
export(NodePath) var closed

onready var door_area = $DoorArea

func init():
	opened = get_node(opened)
	closed = get_node(closed)
	
	door_area.connect('body_entered',self,'_on_body_entered')
	door_area.connect('body_exited',self,'_on_body_exited')

func _on_body_entered(body):
	opened.hide()
	closed.show()
	
func _on_body_exited(body):
	opened.show()
	closed.hide()



