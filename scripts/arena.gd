extends Node2D

signal finished

const ROUND_TIME = 15
const PIPE_TOP = 482
const READY_HEIGHT = 349
const COOLDOWN = 4.5
const STUN_TIME = 1.8
const OFF_SCREEN = Vector2(-300, -300)

var chinese = false
var show_gamepad = false
var state = "intro"
var lives = 3
var attack

func _ready():
	$Intro/Card/GoalEN.visible = not chinese
	$Intro/Card/GoalZH.visible = chinese
	$Intro/Card/Controls.visible = not show_gamepad
	$Intro/Card/GamepadControls.visible = show_gamepad
	$IntroTimer.start(3.6)
	var bar = create_tween()
	bar.tween_property($Intro/Card/Rule, "scale:x", 0.0, 3.6)
	animate_water()

func animate_water():
	var pulse = create_tween().set_loops()
	pulse.tween_property($Target, "modulate:a", 0.58, 0.16)
	pulse.tween_property($Target, "modulate:a", 1.0, 0.16)

	for bubbles in [$AirLeft, $AirMiddle, $AirRight]:
		var rise = create_tween().set_loops()
		rise.tween_property(bubbles, "position:y", 425.0, randf_range(1.3, 2.7))
		rise.tween_property(bubbles, "position:y", 459.0, 0.0)

func _process(_delta):
	if Input.is_action_just_pressed("ui_cancel"):
		finished.emit()
		return

	var splash_pressed = Input.is_action_just_pressed("splash")
	if state == "intro":
		# The same click that starts the game should not skip the instructions.
		if $IntroTimer.time_left == $IntroTimer.wait_time:
			return
		if Input.is_action_just_pressed("ui_accept") or splash_pressed:
			start_game()
	elif state == "playing":
		if splash_pressed and $Cooldown.time_left == 0:
			splash()

func start_game():
	$IntroTimer.stop()
	$Intro.visible = false
	state = "playing"
	$Player.playing = true
	$RoundTimer.start(ROUND_TIME)
	$Music.play()
	aim()

# Lock the target once, so the player has time to dodge.
func aim():
	if state != "playing":
		return
	$Plunger/Stain.visible = false
	$Target.position = $Player.position
	$Target.visible = true
	$WarningSound.play()

	# The bottom of the cup is 11 pixels below the centre of the hit box.
	var landing = $Target.position + Vector2(0, 11)
	var in_pipe = landing.y > PIPE_TOP
	$Hit/Cup.disabled = in_pipe
	$Hit/Pressure.disabled = not in_pipe

	if in_pipe:
		# The cup stops at the opening. The pressure hits inside the pipe.
		landing.y = PIPE_TOP
		$Target.scale.x = 40.0 / 84.0
		$Impact.scale.x = 0.35
		$PlungeSound.pitch_scale = 0.72
	else:
		$Target.scale.x = 1
		$Impact.scale.x = 1
		$PlungeSound.pitch_scale = randf_range(0.94, 1.06)

	move_plunger(landing)

func warning_time():
	if $RoundTimer.time_left < 5:
		return 0.32
	elif $RoundTimer.time_left < 10:
		return 0.49
	return 0.66

func move_plunger(landing):
	var ready_position = Vector2(landing.x, READY_HEIGHT)
	attack = create_tween()
	attack.tween_property($Plunger, "position", ready_position, 0.21)
	attack.tween_interval(warning_time())
	var strike = attack.tween_property($Plunger, "position", landing, 0.14)
	strike.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	attack.tween_callback(land)
	attack.tween_interval(0.18)
	attack.tween_callback(clear_hit)
	attack.tween_property($Plunger, "position", ready_position, 0.23)
	attack.tween_interval(0.15)
	attack.tween_callback(aim)

func land():
	$Target.visible = false
	$Hit.position = $Target.position
	$Impact.position = $Target.position
	$Impact.visible = true
	$PlungeSound.play()

func clear_hit():
	$Hit.position = OFF_SCREEN
	$Impact.visible = false

func _on_hit_body_entered(body):
	if state != "playing" or body != $Player or not $Impact.visible:
		return

	# Move the hit box away so one strike only takes one heart.
	$Hit.position = OFF_SCREEN
	lives -= 1
	var hearts = [$HUD/Heart1, $HUD/Heart2, $HUD/Heart3]
	hearts[lives].modulate.a = 0.18
	$Player.hurt()
	$HurtSound.play()
	if lives == 0:
		end_game(false)

func stop_attack():
	$WarningSound.stop()
	$StunTimer.stop()
	if attack:
		attack.kill()
	$Target.visible = false
	clear_hit()

func splash():
	stop_attack()
	$Cooldown.start(COOLDOWN)
	$StunTimer.start(STUN_TIME)
	$Player.jump()
	$SplashSound.play()
	$Water.position = $Player.position
	$Water.visible = true

	var hand = Vector2($Plunger.position.x, READY_HEIGHT - 124)
	var water = create_tween()
	water.tween_property($Plunger, "position:y", READY_HEIGHT, 0.14)
	water.tween_property($Water, "position", hand, 0.24)
	water.tween_callback(shake_hand)

func shake_hand():
	$Water.visible = false
	if state != "playing":
		return
	$Plunger/Stain.visible = true
	$ShakeSound.play()
	var shake = create_tween().set_loops(4)
	shake.tween_property($Plunger, "rotation_degrees", -7.0, 0.08)
	shake.tween_property($Plunger, "rotation_degrees", 6.0, 0.16)
	shake.tween_property($Plunger, "rotation_degrees", 0.0, 0.08)

func _on_round_timer_timeout():
	end_game(true)

func end_game(won):
	state = "result"
	$Player.playing = false
	$RoundTimer.stop()
	stop_attack()
	$Water.visible = false
	$Music.stop()
	$SplashSound.stop()
	$ShakeSound.stop()
	if won:
		$WinSound.play()
	else:
		$LoseSound.play()

	$Result/Card/WinEN.visible = won and not chinese
	$Result/Card/WinZH.visible = won and chinese
	$Result/Card/LoseEN.visible = not won and not chinese
	$Result/Card/LoseZH.visible = not won and chinese
	$Result.visible = true
	$ReturnTimer.start(2.0)

func _on_return_timer_timeout():
	finished.emit()
