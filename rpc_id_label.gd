extends Label
func _process(_delta: float) -> void:
	self.text = "Local RPC_ID: %s MPA: %s Connected Peers:" % [multiplayer.get_unique_id(), get_multiplayer_authority()]
