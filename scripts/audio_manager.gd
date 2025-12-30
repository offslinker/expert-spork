extends Node

const AUDIO_BUS = "Master"

enum SFX {
	BUTTON_CLICK,
	BUTTON_HOVER,
	TURN_START,
	TURN_END,
	EVENT_TRIGGER,
	RESOURCE_GAIN,
	RESOURCE_LOSS,
	ACHIEVEMENT
}

var sfx_paths = {
	SFX.BUTTON_CLICK: "res://data/audio/sfx/button_click.wav",
	SFX.BUTTON_HOVER: "res://data/audio/sfx/button_hover.wav",
	SFX.TURN_START: "res://data/audio/sfx/turn_start.wav",
	SFX.TURN_END: "res://data/audio/sfx/turn_end.wav",
	SFX.EVENT_TRIGGER: "res://data/audio/sfx/event_trigger.wav",
	SFX.RESOURCE_GAIN: "res://data/audio/sfx/resource_gain.wav",
	SFX.RESOURCE_LOSS: "res://data/audio/sfx/resource_loss.wav",
	SFX.ACHIEVEMENT: "res://data/audio/sfx/achievement.wav"
}

var audio_players = []
var max_concurrent_sounds = 8
var sfx_volume = 1.0
var sfx_enabled = true

func _ready():
	for i in range(max_concurrent_sounds):
		var player = AudioStreamPlayer.new()
		player.bus = AUDIO_BUS
		add_child(player)
		audio_players.append(player)

func play_sfx(sfx_type: SFX):
	if not sfx_enabled:
		return
	
	if not sfx_paths.has(sfx_type):
		push_warning("SFX type not found: %s" % sfx_type)
		return
	
	var path = sfx_paths[sfx_type]
	if not ResourceLoader.exists(path):
		return
	
	var stream = load(path)
	if not stream:
		return
	
	var player = _get_available_player()
	if player:
		player.stream = stream
		player.volume_db = linear_to_db(sfx_volume)
		player.play()

func _get_available_player() -> AudioStreamPlayer:
	for player in audio_players:
		if not player.playing:
			return player
	return audio_players[0]

func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)

func set_sfx_enabled(enabled: bool):
	sfx_enabled = enabled

func stop_all():
	for player in audio_players:
		player.stop()
