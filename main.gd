extends Node3D

var lobby_id : int = 0
var peer : SteamMultiplayerPeer

@export var player_scene : PackedScene

var is_host : bool = false
var is_joining : bool = false

@onready var host_button: Button = $UI/HostButton
@onready var join_button: Button = $UI/JoinButton
@onready var join_button_final: Button = $UI/JoinScreen/JoinButtonFinal
@onready var back_button: Button = $UI/JoinScreen/BackButton
@onready var id_prompt: LineEdit = $UI/JoinScreen/id_prompt


func _ready():
	print("Steam initialized: ", Steam.steamInit(480, true))
	Steam.initRelayNetworkAccess()
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)

func host_lobby():
	Steam.createLobby(Steam.LobbyType.LOBBY_TYPE_PUBLIC, 6)
	is_host = true

func _on_lobby_created(result: int, lobby_id: int):
	if result == Steam.Result.RESULT_OK:
		self.lobby_id = lobby_id
		
		Global.lobby_id = lobby_id
		
		peer = SteamMultiplayerPeer.new()
		peer.server_relay = true
		peer.create_host()
		
		multiplayer.multiplayer_peer = peer
		multiplayer.peer_connected.connect(_add_player)
		multiplayer.peer_disconnected.connect(_remove_player)
		_add_player()
		
		print("Lobby created! Lobby ID: " + str(lobby_id))

func join_lobby(lobby_id : int):
	is_joining = true
	Steam.joinLobby(lobby_id)
	print("join_lobby()")

func _on_lobby_joined(lobby_id : int, permissions : int, locked : bool, response : int):
	
	if !is_joining:
		return
	
	self.lobby_id = lobby_id
	
	peer = SteamMultiplayerPeer.new()
	peer.server_relay = true
	peer.create_client(Steam.getLobbyOwner(lobby_id))
	multiplayer.multiplayer_peer = peer
	
	is_joining = false
	
	$UI/Joining.visible = false
	$UI.visible = false
	
	print("on_lobby_joined()")

func _add_player(id : int = 1):
	var player = player_scene.instantiate()
	player.name = str(id)
	call_deferred("add_child",  player)
	
	print("_add_player()")

func _remove_player(id : int):
	if !self.has_node(str(id)):
		return
	
	self.get_node(str(id)).queue_free()

func _on_host_button_pressed() -> void:
	$UI.visible = false
	host_lobby()


func _on_join_button_pressed() -> void:
	$UI/JoinScreen.visible = true


func _on_back_button_pressed() -> void:
	$UI/JoinScreen.visible = false


func _on_id_prompt_text_changed(new_text: String) -> void:
	join_button_final.disabled = (new_text.length() == 0)


func _on_join_button_final_pressed() -> void:
	$UI/Joining.visible = true
	$UI/JoinScreen.visible = false
	join_lobby(id_prompt.text.to_int())
