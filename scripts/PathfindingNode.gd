extends Node

"""
	PathfindingNode.gd
	
	A* pathfinding implementation.
	Differs from Pathfinding singleton for being able to work
	locally. 
	
"""

var gridmap = null
var star = AStar
var points = {}

func init(gridmap):
	self.gridmap = gridmap
	self.star = AStar.new()
	
	add_points()
	connect_points()
	
func add_points():
	var n = 0
	for point in gridmap.get_used_cells():
		star.add_point(n,point)
		points[point] = n
		
		n += 1

func connect_points():
	for point in star.get_points():
		var p_pos = star.get_point_position(point)
		
		#possible neighbours
		var neighbours = [
			Vector3(p_pos.x+1,p_pos.y,p_pos.z),
			Vector3(p_pos.x-1,p_pos.y,p_pos.z),
			Vector3(p_pos.x+1,p_pos.y,p_pos.z+1),
			Vector3(p_pos.x-1,p_pos.y,p_pos.z-1),
			Vector3(p_pos.x+1,p_pos.y,p_pos.z-1),
			Vector3(p_pos.x-1,p_pos.y,p_pos.z+1),
			Vector3(p_pos.x,p_pos.y,p_pos.z+1),
			Vector3(p_pos.x,p_pos.y,p_pos.z-1),
		]
		
		#connect neighbours
		for neighbour in neighbours:
			var tile = points.keys().find(neighbour)
			
			if tile != -1:
				var id = points[neighbour]
				
				if not star.are_points_connected(point,id,true):
					star.connect_points(point,id,true)
			
			continue
			

func get_simple_path(from,to):
	var from_id = star.get_closest_point(gridmap.world_to_map(from))
	var to_id = star.get_closest_point(gridmap.world_to_map(to))
	
	var path = star.get_id_path(from_id,to_id)
	
	var pos_path = []
	
	for point in path:
		pos_path.append(gridmap.map_to_world(star.get_point_position(point).x,
		star.get_point_position(point).y,star.get_point_position(point).z))
	
	return pos_path


func get_closest_point(point):
	var p = star.get_closest_point(point)
	
	return gridmap.map_to_world(star.get_point_position(p).x,
	star.get_point_position(p).y,star.get_point_position(p).z)
	

func exit():
	star.clear()








