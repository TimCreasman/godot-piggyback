class_name RoomConfigResource
extends Resource

var config: PiggybackRoom.RoomConfig = PiggybackRoom.RoomConfig.new()

# func set_protocol(protocol: PiggybackRoom.Protocol):
# 	
#
# 	var offer_pool_size: int ## The population of the offer peer pool. Defaults to 40.
# 	var offer_timeout: int ## The ttl for an offer peer. Defaults to 120.
# 	var identifier: String ## The human readable identifier for this room. Defaults to "com.piggyback.default"
# 	var protocol: Protocol # Which protocol to use. Defaults to Nostr.
# 	var socket_urls: Array[String] ## An array of websocket urls to connect to. Defaults to the list defined in NostrConnection

# 	var room_id: String ## How this room is identified over the network. Defaults to a sha1 of the config.identifier.
# 	var room_mode: Mode ## See Mode

# 	var auto_start: bool ## Start the offer exchange on initialization. Defaults to true.
#
