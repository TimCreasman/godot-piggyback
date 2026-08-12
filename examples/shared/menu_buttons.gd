extends FlowContainer

signal back_button_down()

func _on_back_button_button_down() -> void:
	back_button_down.emit()
	get_tree().change_scene_to_file("res://examples/root.tscn")

func _on_info_button_button_down() -> void:
	%info_panel_popup.popup_centered()

func _on_room_config_button_button_down() -> void:
	%room_config_popup.popup_centered()
