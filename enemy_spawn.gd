extends Node2D

@export var player: CharacterBody2D

var enemy_scene = preload("res://Enemy/enemy.tscn")

func _on_timer_timeout() -> void:
	_spawn()


func _spawn():
	var ene = enemy_scene.instantiate()

	get_parent().add_child(ene)

	ene.global_position = global_position
	ene.player_node = player
