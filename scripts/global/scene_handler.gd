extends Node

@export var main_menu_packed: PackedScene
@export var game_scene_packed: PackedScene
@export var game_over_scene_packed: PackedScene


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scale_window_to_screen()
	load_main_menu("game_start")


# Godot sizes the window in physical pixels, so on HiDPI screens (e.g. Retina,
# scale 2) the base viewport size would appear shrunk. Enlarge the window by the
# screen's scale factor so it keeps its intended on-screen size.
func scale_window_to_screen() -> void:
	var window := get_window()
	var base_size := Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"))
	window.size = Vector2i(base_size * DisplayServer.screen_get_scale())
	window.move_to_center()


func load_main_menu(origin: String) -> void:
	if origin == "end_game_screen":
		get_node("GameOver").queue_free()
	var main_menu: Control = main_menu_packed.instantiate()
	main_menu.new_game_pressed.connect(new_game)
	main_menu.settings_pressed.connect(settings_open)
	main_menu.exit_pressed.connect(exit_game)
	add_child(main_menu)
	$main_menu_theme.play()

func load_game_over(loser: int) -> void:
	get_node("GameScene").queue_free()
	var game_over: Control = game_over_scene_packed.instantiate()
	add_child(game_over)
	game_over.main_menu.connect(load_main_menu)

func new_game(origin: String) -> void:
	if origin == "main_menu":
		get_node("MainMenu").queue_free()
	var game_scene: Node2D = game_scene_packed.instantiate()
	add_child(game_scene)
<<<<<<< HEAD
	game_scene.goto_main_menu.connect(load_main_menu)
	$main_menu_theme.stop()
=======
	game_scene.game_over.connect(load_game_over)
>>>>>>> 9a0716e8f9ec99bae5617f52486ac0bad456ab07


func settings_open(_origin: String) -> void:
	pass


func exit_game(_origin: String) -> void:
	get_tree().quit()
