extends CharacterBody2D

signal dead

var player_node: CharacterBody2D
var player_chase = false

var speed = 400
var Health = 100

func _Health():
	$Health_ProgressBar.value = Health
	if Health == 0:
		$Health_ProgressBar.visible = false


func _physics_process(_delta: float) -> void:
	_Health()
	if speed >= 0:
		$Enemy_anim.play("default")
	if speed <= 0:
		$Hit_box/CollisionShape2D.disabled = true
		$CollisionShape2D.disabled = true
		$Enemy_anim.play("hurt")
	
	if is_instance_valid(player_node):
		var direction := global_position.direction_to(player_node.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

func _on_hit_box_area_entered(_area: Area2D) -> void:
	if _area.name == "Attack_HitBox":
		Health = 0
		speed = 0 
		$AnimationPlayer.play("Death")
		$Death_Timer.start()
		player_chase = false
		emit_signal("dead")

func _on_chase_box_body_entered(_body: Node2D) -> void:
	if _body.name == "player":
		player_node = _body
		player_chase = true

func _on_chase_box_body_exited(_body: Node2D) -> void:
	if _body == player_node:
		player_chase = false
		velocity = Vector2.ZERO

func _on_death_timer_timeout() -> void:
	queue_free()
