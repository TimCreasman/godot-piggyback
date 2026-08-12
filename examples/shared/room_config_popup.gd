extends Popup

@export var room_config_resource : RoomConfigResource
@export var editable := true

func _ready():
	%OfferPoolSize.value = room_config_resource.config.offer_pool_size
	%OfferPoolSize.value_changed.connect(_on_offer_pool_size_change)

	%OfferTimeout.value = room_config_resource.config.offer_timeout
	%OfferTimeout.value_changed.connect(_on_offer_timeout_change)

	%Identifier.text = room_config_resource.config.identifier
	%Identifier.text_changed.connect(_on_room_id_change)

	%Protocol.selected = room_config_resource.config.protocol
	%Protocol.item_selected.connect(_on_protocol_change)

	for url in room_config_resource.config.socket_urls :
		%SocketUrls.add_item(url)

	%AutoStart.button_pressed = room_config_resource.config.auto_start
	%AutoStart.toggled.connect(_on_auto_start_change)

	_set_editable()

func _on_offer_pool_size_change(value: float):
	room_config_resource.config.offer_pool_size = int(value)

func _on_offer_timeout_change(value: float):
	room_config_resource.config.offer_timeout = int(value)

func _on_room_id_change(value: String):
	room_config_resource.config.identifier = value

func _on_protocol_change(index: int):
	room_config_resource.config.protocol = index as PiggybackRoom.Protocol

	match index as PiggybackRoom.Protocol:
		PiggybackRoom.Protocol.TRACKER:
			%OfferTimeout.editable = true
			%OfferPoolSize.editable = true
		PiggybackRoom.Protocol.NOSTR:
			%OfferTimeout.editable = false
			%OfferPoolSize.editable = false

	# Reset urls
	room_config_resource.config = PiggybackRoom.RoomConfig.new(room_config_resource.config.to_dict())
	%SocketUrls.clear()
	for url in room_config_resource.config.socket_urls :
		%SocketUrls.add_item(url)

func _on_auto_start_change(value: bool):
	room_config_resource.config.auto_start = value

func _on_close_button_button_down() -> void:
	hide()

func _set_editable():
	%OfferPoolSize.editable = editable
	%OfferTimeout.editable = editable
	%Identifier.editable = editable
	%Protocol.disabled = !editable
	%AutoStart.disabled = !editable
