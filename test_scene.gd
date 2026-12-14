extends Node

func _on_player_clockout() -> void:
	$"TileMapLayer(Wall)".queue_free()
	$AnimationPlayer.play("Yay")

func _on_exit_portal_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		get_tree().change_scene_to_file("res://Scenes/scene_2.tscn")
