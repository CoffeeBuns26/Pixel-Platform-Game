extends CharacterBody2D

var SPEED = 25
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var chase = false
var attacking = false
var player

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	if chase == true:
		if get_node("AnimatedSprite2D").animation != "Death":
			get_node("AnimatedSprite2D").play("Run")
		player = get_node("../../Player/Player")
		var direction = (player.position - self.position).normalized()
		if direction.x > 0:
			get_node("AnimatedSprite2D").flip_h = true
		else:
			get_node("AnimatedSprite2D").flip_h = false
		velocity.x = direction.x * SPEED
	else:
		if get_node("AnimatedSprite2D").animation != "Death":
			get_node("AnimatedSprite2D").play("Idle")
		velocity.x = 0
	move_and_slide()

func _on_player_detect_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		chase = true

func _on_player_detect_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		chase = false



func _on_player_attack_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		attacking = true


func _on_player_attack_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		attacking = false
