extends Node

func _on_exit_portal_body_entered(_body: Node2D) -> void:
	get_tree().change_scene_to_file("res://Scenes/scene_3.tscn")


func _on_player_clockout() -> void:
	$AnimationPlayer.play("yay")
