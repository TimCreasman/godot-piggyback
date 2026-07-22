extends Label
func _process(_delta: float) -> void:
	self.text = "Local RPC_ID: %s Connected Peers:" % multiplayer.get_unique_id()
