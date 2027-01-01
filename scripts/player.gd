extends CharacterBody2D

const SPEED = 180
const DIVE_SPEED = 136

var playing = false
var in_pipe = false

func _ready():
	var bob = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property($Body, "rotation_degrees", -2.0, 0.68)
	bob.tween_property($Body, "rotation_degrees", 2.0, 0.68)

func _physics_process(_delta):
	if not playing:
		return

	read_movement()
	check_pipe()
	if in_pipe:
		velocity.x = 0
	move_and_slide()

func read_movement():
	velocity = Vector2.ZERO
	if Input.is_action_pressed("left_swim"):
		velocity.x = -SPEED
	elif Input.is_action_pressed("right_swim"):
		velocity.x = SPEED

	if Input.is_action_pressed("up_swim"):
		velocity.y = -DIVE_SPEED
	elif Input.is_action_pressed("down_swim"):
		velocity.y = DIVE_SPEED

func check_pipe():
	# Let the player turn sideways again near the top of the pipe.
	if in_pipe:
		if position.y <= 443:
			turn_into_pipe(false)
		elif position.y < 458 and velocity.y == 0 and velocity.x != 0:
			turn_into_pipe(false)
	elif velocity.y > 0 and position.y >= 445:
		if position.x >= 710 and position.x <= 754:
			position.x = 732
			turn_into_pipe(true)

func turn_into_pipe(diving):
	in_pipe = diving
	$Swim.disabled = diving
	$Dive.disabled = not diving

	if diving:
		$DiveSound.play()
		$Body/Avatar.rotation_degrees = 90
		$Body/Avatar.scale = Vector2(0.69, 0.60)
	else:
		$Body/Avatar.rotation_degrees = 0
		$Body/Avatar.scale = Vector2.ONE

func jump():
	var jump_height = 320 - position.y
	var hop = create_tween().set_trans(Tween.TRANS_QUAD)
	hop.tween_property($Body, "position:y", jump_height, 0.20).set_ease(Tween.EASE_OUT)
	hop.tween_property($Body, "position:y", 0.0, 0.24).set_ease(Tween.EASE_IN)

func hurt():
	var flash = create_tween().set_loops(3)
	flash.tween_property($Body, "modulate:a", 0.24, 0.09)
	flash.tween_property($Body, "modulate:a", 1.0, 0.09)
