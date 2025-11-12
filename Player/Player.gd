extends CharacterBody2D


@export var SPEED: float = 200.0
@export var JUMP_VELOCITY: float = -300.0
@export var double_JUMP_Velocity:float = -250

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_zone = $AttackZone

@export var gravity = 1000
var has_double_jump: bool = false
var animation_locked: bool = false
var direction: Vector2 = Vector2.ZERO
var was_in_air: bool = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and !Game.is_climbing:
		velocity.y += gravity * delta
		was_in_air = true
	else:
		has_double_jump = false
		
		if was_in_air == true:
			land()
			
		was_in_air = false
	if Game.is_climbing:
		if Input.is_action_pressed("ui_down"):
			$AnimatedSprite2D.play("Climb")
			velocity.y = SPEED * delta * 10
		elif Input.is_action_pressed("ui_up"):
			$AnimatedSprite2D.play("Climb")
			velocity.y = -SPEED * delta * 10
		else:
			$AnimatedSprite2D.play("Idle")
			velocity.y = 0

	# Attack
	if Input.is_action_pressed("ui_attack") and !Game.is_attacking:
		start_attack("Attack")
	elif Input.is_action_pressed("ui_rattack") and !Game.is_attacking:
		start_attack("DoubleAttack")


	# Handle jump.
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			jump()
		elif not has_double_jump:
			double_jump()

	# Get the input direction and handle the movement/deceleration.
	direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if direction.x != 0 && animated_sprite.animation != "Fall":
		velocity.x = direction.x * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	update_animation()
	update_facing_direction()

func start_attack(name:String) -> void:
	if animation_locked:
		return
	Game.is_attacking = true # tells the game my char is attacking
	animation_locked = true # don't let other code change the clip
	velocity.x = 0
	animated_sprite.play(name)

func update_animation() -> void:
	if animation_locked or Game.is_attacking:
		return
		
	if not is_on_floor():
		animated_sprite.play("Jumploop")
	elif direction.x != 0:
		animated_sprite.play("Run")
	else:
		animated_sprite.play("Idle")

func update_facing_direction():
	if direction.x > 0:
		animated_sprite.flip_h = false
		attack_zone.scale.x = 1
	elif direction.x < 0:
		animated_sprite.flip_h = true
		attack_zone.scale.x = -1

func jump():
	velocity.y = JUMP_VELOCITY
	animated_sprite.play("Jump")
	animation_locked = true

func double_jump():
	velocity.y = double_JUMP_Velocity
	animated_sprite.play("DoubleJump")
	animation_locked = true
	has_double_jump = true

func land():
	animated_sprite.play("Fall")
	Game.is_attacking = false
	animation_locked = false


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation in ["Attack", "DoubleAttack"]:
		Game.is_attacking = false
	if animated_sprite.animation in ["Jump", "DoubleJump", "Fall", "Attack", "DoubleAttack"]:
		animation_locked = false
