extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_hitbox: Area2D = $SwordHitbox
@onready var sword_collusion: CollisionShape2D = $SwordHitbox/CollisionShape2D
var side = 1
const SPEED = 375
const JUMP_VELOCITY = -400.0
var is_attacking = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	#ATTACK INPUT
	if Input.is_action_just_pressed("Attack1") and not is_attacking:
		is_attacking = true
		animated_sprite_2d.play("Attack")
		velocity.x = 0
		return
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		animated_sprite_2d.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	if is_attacking:
		return #block other animations
	if not is_on_floor():
		animated_sprite_2d.play("Jump")
	elif velocity.x != 0:
		animated_sprite_2d.play("Run")
	else:
		animated_sprite_2d.play("Idle")


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "Attack":
		is_attacking = false


func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite_2d.animation != "Attack":
		sword_collusion.disabled = true
		return
	if animated_sprite_2d.flip_h:
		side = -1
	else:
		side = 1
	var frame = animated_sprite_2d.frame
	match frame:
		13:
			update_hitbox(29,-173, 75)
		14:
			update_hitbox(122,-128,135)
		15:
			update_hitbox(152,-24,7.5)
		16:
			update_hitbox(136,-22,186)
		27:
			update_hitbox(147,-22,186)
		28:
			update_hitbox(149,-87,336)
		29:
			update_hitbox(89,-158,291)
		30:
			update_hitbox(34,-170,256)
		_:
			sword_collusion.disabled = true
func update_hitbox(x, y, angle):
	sword_hitbox.position = Vector2(x * side, y)
	sword_hitbox.rotation_degrees = angle * side
	sword_collusion.disabled = false
