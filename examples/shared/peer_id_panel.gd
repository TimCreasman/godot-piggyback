extends Control
var piggyback_room: PiggybackRoom

@onready var peer_list = $peer_list

@export var connected_peers: ConnectedPeers

func _ready():
	connected_peers.peer_added.connect(_peer_added)
	connected_peers.peer_removed.connect(_peer_removed)

	peer_list.add_item(str(multiplayer.get_unique_id()))

func _peer_added(peer_rpc_id: int, peer: PiggybackPeer):
	peer_list.add_item(_peer_item_text(peer_rpc_id, peer))
	peer_list.sort_items_by_text()

func _peer_removed(peer_rpc_id: int, peer: PiggybackPeer):
	peer_list.remove_item(_find_peer_item(_peer_item_text(peer_rpc_id, peer)))
	peer_list.sort_items_by_text()

func _peer_item_text(peer_rpc_id: int, peer: PiggybackPeer) -> String:
	return "RPC ID: %s Peer ID: %s" % [peer_rpc_id, peer.id]

func _find_peer_item(peer_text) -> int:
	for i in peer_list.item_count:
		print(peer_list.get_item_text(i))
		if peer_list.get_item_text(i) == peer_text:
			return i
	return -1
