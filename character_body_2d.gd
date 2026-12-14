extends CharacterBody2D

signal Clockout


const Damage = 20
const Dash = 1500
const KnockBack = -7000
const Deaths = 1
@export var Speed = 600
@export var ACC = 30
@export var Health = 100
@export var Score = 0
@export var is_Attacking = false
@export var is_Knockback = false
@export var portal : Area2D
@onready var camera: Camera2D = $Camera_pivot/Camera2D
var shake_strength := 0.0
var shake_fade := 8.0
var dash = false
var run = false
var stop = false

func _ready() -> void:
	$Attack_HitBox.visible = false
	$Attack_HitBox/CollisionShape2D.disabled = true
	is_Knockback = false
	$Hud/Timer.start()
	get_tree().paused = false
	$Hud/Pause_menu.visible = false
	$Hud/Dead_menu.visible = false
	$Hud/AnimationPlayer.play("Open")
	
func _Score():
	var Score_Lable = $Hud/Score_
	Score_Lable.text = "Score : " + str(Score)
	if Score == 0:
		Score_Lable.text = "Score : " + str(Score)
	if Score > 90:
		Score_Lable.text = "Score : " + str(Score)

func _Health():
	$Health_ProgressBar.value = Health
	
	if Health <= 0:
		get_tree().paused = true
		$Hud/Dead_menu.visible = true

func _anim():
	var direction: Vector2 = Input.get_vector("Left(A)","Right(D)","Up(w)","Down(S)")
	var direction1:= Input.get_axis("Left(A)", "Right(D)")
	var direction2:= Input.get_axis("Up(w)", "Down(S)")
	
	if run:
		velocity.x = move_toward(velocity.x ,Speed * direction.x, ACC)
		velocity.y = move_toward(velocity.y ,Speed * direction.y, ACC)
		$CPUParticles2D.emitting = false
		$floor_efx.stop()
		$floor_efx.visible = false
		$Player_anim.play("run")
		stop = false
	if dash:
		velocity.x = Dash * direction1
		velocity.y = Dash * direction2
		$Player_anim.play("Attack")
		$floor_efx.play("default")
		$floor_efx.visible = true
		$CPUParticles2D.emitting = true
		run = false
		stop = false
	if stop:
		velocity.x = 0
		velocity.y = 0
		$Player_anim.play("default")
		$floor_efx.stop()
		$CPUParticles2D.emitting = false
		dash = false

func _Count_down():
	var Time_Left = $Hud/Timer.time_left
	@warning_ignore("shadowed_global_identifier")
	var min = floor(Time_Left / 60)
	var sec = int(Time_Left) % 60
	return[min , sec]

func _process(delta: float) -> void:
	$Hud/Timer/Label.text = "%02d:%02d" % _Count_down()
	
	if portal != null:
		$DirectArrow.look_at(portal.global_position)
	$DirectArrow.rotation -= deg_to_rad(90)
	
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0.0, shake_fade * delta)

		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	
	
	else:
		camera.offset = Vector2.ZERO

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("Pause(Esc)"):
		if get_tree().paused:
			$Hud/Pause_menu.visible = false
			get_tree().paused = false
		else:
			$Hud/Pause_menu.visible = true
			get_tree().paused = true

func _physics_process(_delta):
	_Health()
	_anim()
	_Score()
	var direction: Vector2 = Input.get_vector("Left(A)","Right(D)","Up(w)","Down(S)")
	@warning_ignore("unused_variable")
	var direction1:= Input.get_axis("Left(A)", "Right(D)")
	@warning_ignore("unused_variable")
	var direction2:= Input.get_axis("Up(w)", "Down(S)")
	
	velocity.x = move_toward(velocity.x ,Speed * direction.x, ACC)
	velocity.y = move_toward(velocity.y ,Speed * direction.y, ACC)
	
	if velocity.x == move_toward(velocity.x ,Speed * direction.x, ACC) and velocity.y == move_toward(velocity.y ,Speed * direction.y, ACC):
		run = true
		stop = false
	
	if velocity.x == 0 and velocity.y == 0:
		dash = false
		stop = true
	
	if Input.is_action_pressed("Attack(K)"):
		dash = true
		$Attack_HitBox.visible = true
		$Attack_HitBox/CollisionShape2D.disabled = false
		screen_shake(4.0)
	
	if Input.is_action_just_pressed("Attack(K)"):
		$Wirl_Sound.play()
		$CPUParticles2D.emitting = true

	if Input.is_action_just_released("Attack(K)"):
		$Attack_HitBox.visible = false
		$Attack_HitBox/CollisionShape2D.disabled = true
		$Wirl_Sound.stop()
		dash = false
		run = true

	move_and_slide()

func _on_damage_hitbox_body_entered(_body: Node2D) -> void:
	Health -= Damage
	$Hurt_Sound.play()
	screen_shake(6.0)

func _on_knock_back_hitbox_body_entered(_body: Node2D) -> void:
	is_Knockback = true

func _on_knock_back_hitbox_body_exited(_body: Node2D) -> void:
	is_Knockback = false

func screen_shake(strength: float = 8.0) -> void:
	shake_strength = strength

func _on_button_3_pressed() -> void:
	get_tree().paused = false
	$Hud/Pause_menu.visible = false

func _on_button_2_pressed() -> void:
	get_tree().quit()

func _on_button_4_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
	queue_free()

func _on_timer_timeout() -> void:
	$Hud/Timer/Portal_sound.play()
	$Cheering_Sound.play()
	$Hud/AnimationPlayer.play("Portal_Open")
	emit_signal("Clockout")

func _on_attack_hit_box_area_entered(_area: Area2D) -> void:
	Score += 1
