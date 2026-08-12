extends Node2D

@export var connected_peers : ConnectedPeers
@export var room_config_resource : RoomConfigResource

var _lobby : PiggybackLobby
var _selected_room

@onready var _room_join_btn = $CanvasLayer/UI/VBoxContainer/HBoxContainer/room_list_control/VBoxContainer/room_join_btn
@onready var _room_create_btn = $CanvasLayer/UI/VBoxContainer/HBoxContainer/room_list_control/VBoxContainer/room_create_btn
@onready var _room_leave_btn = $CanvasLayer/UI/VBoxContainer/HBoxContainer/current_room/VBoxContainer/room_leave_btn
@onready var _room_name_edit = $CanvasLayer/UI/VBoxContainer/HBoxContainer/room_list_control/VBoxContainer/room_name_edit

@onready var _room_list: ItemList = $CanvasLayer/UI/VBoxContainer/HBoxContainer/room_list_control/VBoxContainer/room_list
@onready var _room_log = $CanvasLayer/UI/VBoxContainer/HBoxContainer/current_room/VBoxContainer/room_log

func _ready():
	_lobby = PiggybackLobby.new(room_config_resource.config.to_dict())

	_lobby.joined_room.connect(self._on_joined_room)
	_lobby.left_room.connect(self._on_left_room)
	_lobby.room_created.connect(self._on_room_created)
	_lobby.room_updated.connect(self._on_room_updated)
	_lobby.room_closed.connect(self._on_room_closed)

	_lobby.create_room({ "name": "Test" })

# Private methods

# Callbacks
func _on_joined_room(room: PiggybackRoom):
	room.peer_joined.connect(self._on_peer_joined_room)
	room.peer_left.connect(self._on_peer_left_room)
	room.peer_joined.connect(connected_peers.add_peer)
	room.peer_left.connect(connected_peers.remove_peer)
	_room_join_btn.disabled = true
	_room_create_btn.disabled = true
	_room_log.text = "You joined the room: %s\n" % [room.id]
	_room_leave_btn.disabled = false

func _on_left_room(_room: PiggybackRoom):
	_room_log.text += "You left the room\n"
	_room_leave_btn.disabled = true
	_room_join_btn.disabled = false
	_room_create_btn.disabled = false

func _on_room_created(room: Dictionary) -> void:
	var room_name = "Unnamed room (%s)" % [room.id]
	if "name" in room.meta and room.meta.name != "":
		room_name = room.meta.name

	var index := _room_list.add_item(room_name)
	_room_list.set_item_metadata(index, room)

func _on_room_updated(room: Dictionary) -> void:
	for i in _room_list.item_count:
		var list_room = _room_list.get_item_metadata(i)
		if list_room.id != room.id: continue
		_room_list.set_item_metadata(i, room)

		if "name" in room.meta and room.meta.name != "":
			_room_list.set_item_text(i, room.meta.name)

		return

func _on_room_closed(room: Dictionary) -> void:
	for i in _room_list.item_count:
		var list_room = _room_list.get_item_metadata(i)
		if list_room.id != room.id: continue
		_room_list.remove_item(i)
		return

func _on_peer_joined_room(_rpc_id: int, peer: PiggybackPeer):
	_room_log.text += "Peer joined the room (id: %s)\n" % [peer.id]

func _on_peer_left_room(_rpc_id: int, peer: PiggybackPeer):
	_room_log.text += "Peer left the room (id: %s)\n" % [peer.id]

# UI Callbacks
func _on_room_create_btn_pressed() -> void:
	if _lobby.current_room != null: return
	_lobby.create_room({ "name": _room_name_edit.text })

func _on_room_list_item_selected(index: int):
	if _lobby.current_room != null: return
	_selected_room = _room_list.get_item_metadata(index)
	_room_join_btn.disabled = false

func _on_room_list_empty_clicked(_at_position, _mouse_button_index):
	if _lobby.current_room != null: return
	_room_list.deselect_all()
	_selected_room = null
	_room_join_btn.disabled = true

func _on_room_leave_btn_pressed():
	if _lobby.current_room == null: return
	_lobby.leave_room()

func _on_room_join_btn_pressed():
	if _lobby.current_room != null: return
	if _selected_room == null: return
	_lobby.join_room(_selected_room.id)
