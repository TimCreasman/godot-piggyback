extends Node2D

func _on_bobble_btn_pressed():
	get_tree().change_scene_to_file("res://examples/bobble/bobble.tscn")

func _on_lobby_btn_pressed():
	get_tree().change_scene_to_file("res://examples/lobby/lobby.tscn")

func _on_server_client_btn_pressed():
	get_tree().change_scene_to_file("res://examples/server_client/server_client.tscn")

func _on_room_config_btn_button_down() -> void:
	%room_config_popup.popup_centered()
