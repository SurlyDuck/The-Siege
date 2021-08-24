tool
extends Node

"""
Handles destruction of the parent node

When `destroy` is called, the parent node gets removed
and shards are added to the `shard_container`. A `shard_template` is used
to configure how the `shard_scene` will be converted to `RigidBodies`.
"""

export var shard_template : PackedScene = preload("res://addons/destruction/ShardTemplates/DefaultShardTemplate.tscn")
export var shard_scene : PackedScene
export var shard_container := @"../../" setget set_shard_container

const DestructionUtils = preload("res://addons/destruction/DestructionUtils.gd")

func destroy() -> void:
	#print(get_node(shard_container).get_global_transform().origin)
	get_node(shard_container).get_global_transform().origin = get_parent().get_parent().get_global_transform().origin
	#print(get_node(shard_container).get_global_transform().origin)
	
	var shards := DestructionUtils.create_shards(shard_scene.instance(), shard_template)
	get_node(shard_container).add_child(shards)
	
	
	#Steapa note: had to make this to change collision layer masks for the shards
	for shard in shards.get_children():
		shard.set_collision_layer(4)
		shard.set_collision_mask(4)
	
	get_parent().hide()
	
	

func set_shard_container(to : NodePath) -> void:
	shard_container = to
	update_configuration_warning()


func _notification(what : int) -> void:
	if what == NOTIFICATION_PATH_CHANGED:
		update_configuration_warning()


func _get_configuration_warning() -> String:
	return "The shard container is a PhysicsBody or has a PhysicsBody as a parent. This will make the shards added to it behave in unexpected ways." if get_node(shard_container) is PhysicsBody or _has_parent_of_type(get_node(shard_container), PhysicsBody) else ""


static func _has_parent_of_type(node : Node, type) -> bool:
	if not node.get_parent():
		return false
	if node.get_parent() is type:
		return true
	return _has_parent_of_type(node.get_parent(), type)
