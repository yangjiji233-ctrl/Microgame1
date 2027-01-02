extends Control

var game_scene = preload("res://scenes/arena.tscn")
var game
var chinese = false
var show_gamepad = false
var mouse_click = false

func _ready():
	show_menu()

func show_menu():
	$Menu.visible = true
	update_language()
	focus_start()

func focus_start():
	$Menu/Start.grab_focus()
	$Menu/Start/Arrow.visible = false

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		mouse_click = true
	elif event.is_action_pressed("ui_accept"):
		mouse_click = false

# The lettering is part of the drawings. Each language needs its own button positions.
func update_language():
	$Menu/English.visible = not chinese
	$Menu/Chinese.visible = chinese

	if chinese:
		place_button($Menu/Start, 816, 423, 235, 109)
		place_button($Menu/Exit, 814, 532, 246, 132)
	else:
		place_button($Menu/Start, 780, 456, 252, 94)
		place_button($Menu/Exit, 792, 550, 204, 112)

func place_button(button, x, y, width, height):
	button.position = Vector2(x, y)
	button.size = Vector2(width, height)

func _on_language_pressed():
	$MenuSound.play()
	chinese = not chinese
	update_language()
	if mouse_click:
		focus_start()

func _on_device_pressed():
	$MenuSound.play()
	show_gamepad = not show_gamepad
	$Menu/Device/Keyboard.visible = not show_gamepad
	$Menu/Device/Gamepad.visible = show_gamepad
	if mouse_click:
		focus_start()

func _on_start_pressed():
	$StartSound.play()
	$Menu.visible = false
	game = game_scene.instantiate()
	game.chinese = chinese
	game.show_gamepad = show_gamepad
	game.finished.connect(return_to_menu)
	add_child(game)

func return_to_menu():
	game.queue_free()
	show_menu()

func _on_exit_pressed():
	get_tree().quit()
