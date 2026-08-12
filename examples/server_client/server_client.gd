extends Node2D

var server_room: PiggybackRoom
var client_room: PiggybackRoom

@export var connected_peers : ConnectedPeers

@onready var _start_server = %start_server
@onready var _server_roomid_edit = %server_roomid_edit

@onready var _start_client = %start_client
@onready var _client_roomid_edit = %client_roomid_edit

@onready var _logs = %logs

@export var room_config_resource : RoomConfigResource

func _ready():
	pass

func _on_start_server_pressed():
	room_config_resource.config.room_mode = PiggybackRoom.Mode.SERVER

	_start_server.disabled = true
	server_room = PiggybackRoom.create_server_room(room_config_resource.config.to_dict())
	_server_roomid_edit.text = server_room.id
	_client_roomid_edit.text = server_room.id
	_start_client.disabled = false
	_logs.text += "[Server] Joined (room_id=%s)\n" % [server_room.id]

	server_room.peer_joined.connect(func(_id: int, peer: PiggybackPeer):
		_logs.text += "[Server] Peer joined (id=%s)\n" % [peer.id]
	)
	server_room.peer_joined.connect(connected_peers.add_peer)
	server_room.peer_left.connect(func(_id: int, peer: PiggybackPeer):
		_logs.text += "[Server] Peer left (id=%s)\n" % [peer.id]
	)
	server_room.peer_left.connect(connected_peers.remove_peer)

func _on_start_client_pressed():
	room_config_resource.config.room_mode = PiggybackRoom.Mode.CLIENT

	_start_client.disabled = true
	_client_roomid_edit.editable = false
	client_room = PiggybackRoom.create_client_room(_client_roomid_edit.text, room_config_resource.config.to_dict())
	_logs.text += "[Client] Joined (room_id=%s)\n" % [_client_roomid_edit.text]

	client_room.peer_joined.connect(func(_id: int, peer: PiggybackPeer):
		_logs.text += "[Client] Peer joined (id=%s)\n" % [peer.id]
	)
	client_room.peer_joined.connect(connected_peers.add_peer)
	client_room.peer_left.connect(func(_id: int, peer: PiggybackPeer):
		_logs.text += "[Client] Peer left (id=%s)\n" % [peer.id]
	)
	client_room.peer_left.connect(connected_peers.remove_peer)

func _on_client_roomid_edit_text_changed(new_text):
	_start_client.disabled = new_text.length() == 0
