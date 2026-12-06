extends Control

signal main_menu(origin: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	#$AudioStreamPlayer.play()
	#for player in Main.result.size():
		#get_node("place_%d" % (player+1)).texture = Main.result[player] 
	#Main.result = []


func _on_texture_button_pressed() -> void:
	main_menu.emit("end_game_screen")
