extends CharacterBody2D

signal dead

@onready var player_node : CharacterBody2D = get_parent().get_node("player")
var player_chase : bool = false

var speed = 1
var Health = 300

func _Health():
	$Health_ProgressBar.value = Health
	if Health == 0:
		$Health_ProgressBar.visible = false
		$AnimationPlayer.play("Death")
		$Death_Timer.start()
		player_chase = false
		emit_signal("dead")

func _physics_process(_delta: float) -> void:
	_Health()

	if is_instance_valid(player_node):
		var direction := global_position.direction_to(player_node.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()


func _on_hit_box_area_entered(_area: Area2D) -> void:
	if _area.name == "Attack_HitBox":
		Health -= 50
		player_chase = true



func _on_death_timer_timeout() -> void:
	queue_free()


func _on_chase_box_body_entered(body: Node2D) -> void:
	if body.name == "player":
		player_node = body
		player_chase = true

func _on_chase_box_body_exited(body: Node2D) -> void:
	if body.name == "player":
		player_node = null
		player_chase = true
