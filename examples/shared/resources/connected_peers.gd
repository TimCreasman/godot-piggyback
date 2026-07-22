## A set of connected players
class_name ConnectedPeers
extends Resource

signal peer_added(id: int, peer: PiggybackPeer)
signal peer_removed(id: int, peer: PiggybackPeer)

var peers: Dictionary = {}:
	get:
		return peers
	set(_value):
		push_error("do not set peers directly")

func add_peer(rpc_id, peer: PiggybackPeer):
	if rpc_id in peers: return # That peer is already known
	peers[rpc_id] = peer
	peer_added.emit(rpc_id, peer)

func remove_peer(rpc_id, peer: PiggybackPeer) -> void:
	if not rpc_id in peers: return # That peer is not known

	peers.erase(rpc_id)
	peer_removed.emit(rpc_id, peer)
