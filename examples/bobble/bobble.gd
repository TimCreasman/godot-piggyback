extends Node2D
const PlayerComponent := preload("./components/player.tscn")

@export var connected_peers : ConnectedPeers

var piggyback_room := PiggybackRoom.create_mesh_room({
	"protocol": PiggybackRoom.Protocol.NOSTR,
})

var players := {}
var local_player:
	get:
		if not piggyback_room.peer_id in players: return null
		return players[piggyback_room.peer_id]

@onready var _ui_chat_history = $CanvasLayer/UI/VBoxContainer/chat_history
@onready var _ui_chat_input = $CanvasLayer/UI/VBoxContainer/HBoxContainer/chat_input

func _init():
	piggyback_room.peer_joined.connect(self._on_peer_joined)
	piggyback_room.peer_left.connect(self._on_peer_left)

func _enter_tree():
	multiplayer.multiplayer_peer = piggyback_room

func _ready():
	# Connect resource to signal
	piggyback_room.peer_joined.connect(connected_peers.add_peer)
	piggyback_room.peer_left.connect(connected_peers.remove_peer)
	_add_player(piggyback_room.peer_id, multiplayer.get_unique_id()) # Add ourself

func _add_player(peer_id: String, authority_id: int) -> void:
	if peer_id in players: return # That peer is already known

	var node := PlayerComponent.instantiate()
	node.name = peer_id # The node must have the same name for every person. Otherwise syncing it will fail because path mismatch
	node.position = Vector2(randi() % 500, randi() % 500)
	players[peer_id] = node
	$Players.add_child(node)
	node.set_multiplayer_authority(authority_id)

func _remove_player(peer_id: String) -> void:
	if not peer_id in players: return # That peer is not known
	if $Players.has_node(peer_id):
		$Players.remove_child($Players.get_node(peer_id))

# Peer callbacks
func _on_peer_joined(peer_rpc_id: int, peer: PiggybackPeer) -> void:
	# Listen to events the other peer may send
	peer.on_event("chat", self._on_peer_chat.bind(peer))
	peer.on_event("secret", self._on_peer_secret.bind(peer))
	_add_player(peer.id, peer_rpc_id) # Create the player

func _on_peer_left(_peer_rpc_id: int, peer: PiggybackPeer) -> void:
	_remove_player(peer.id)

func _on_peer_chat(message: String, peer: PiggybackPeer) -> void:
	_ui_chat_history.text += "\n%s: %s" % [peer.id, message]
	players[peer.id].set_message(message)

func _on_peer_secret(peer: PiggybackPeer) -> void:
	var sprite: Sprite2D = players[peer.id].get_node("Sprite2D")
	sprite.modulate = Color.from_hsv((randi() % 12) / 12.0, 1, 1)

# UI Callbacks
func _on_line_edit_text_submitted(new_text) -> void:
	if new_text == "": return
	_ui_chat_input.text = ""
	_ui_chat_history.text += "\n%s (Me): %s" % [piggyback_room.peer_id, new_text]
	local_player.set_message(new_text)
	piggyback_room.send_event("chat", [new_text])

func _on_secret_button_pressed() -> void:
	piggyback_room.send_event("secret")

func _on_chat_send_pressed() -> void:
	_on_line_edit_text_submitted(_ui_chat_input.text)

func _on_back_button_pressed() -> void:
	piggyback_room.close()
