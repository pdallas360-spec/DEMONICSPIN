extends Node

func _on_exit_portal_body_entered(body: Node2D) -> void:
	get_tree().change_scene_to_file("res://Scenes/Scene_1.tscn")
