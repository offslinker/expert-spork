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

enum MusicTrack {
	MENU,
	GENESIS,
	COLONIAL,
	LIBERATION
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

var music_paths = {
	MusicTrack.MENU: "res://data/audio/music/menu.wav",
	MusicTrack.GENESIS: "res://data/audio/music/genesis.wav",
	MusicTrack.COLONIAL: "res://data/audio/music/colonial.wav",
	MusicTrack.LIBERATION: "res://data/audio/music/liberation.wav"
}

var audio_players = []
var max_concurrent_sounds = 8
var sfx_volume = 1.0
var sfx_enabled = true

var music_player: AudioStreamPlayer
var current_music_track: MusicTrack = MusicTrack.MENU
var music_volume = 0.5
var music_enabled = true
var fade_duration = 2.0

func _ready():
	for i in range(max_concurrent_sounds):
		var player = AudioStreamPlayer.new()
		player.bus = AUDIO_BUS
		add_child(player)
		audio_players.append(player)
	
	music_player = AudioStreamPlayer.new()
	music_player.bus = AUDIO_BUS
	add_child(music_player)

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

func play_music(track: MusicTrack, fade_in: bool = true):
	if not music_enabled:
		return
	
	if current_music_track == track and music_player.playing:
		return
	
	if not music_paths.has(track):
		push_warning("Music track not found: %s" % track)
		return
	
	var path = music_paths[track]
	if not ResourceLoader.exists(path):
		return
	
	var stream = load(path)
	if not stream:
		return
	
	if music_player.playing and fade_in:
		await _fade_out_music()
	
	music_player.stream = stream
	current_music_track = track
	
	if fade_in:
		music_player.volume_db = -80
		music_player.play()
		await _fade_in_music()
	else:
		music_player.volume_db = linear_to_db(music_volume)
		music_player.play()

func stop_music(fade_out: bool = true):
	if not music_player.playing:
		return
	
	if fade_out:
		await _fade_out_music()
	else:
		music_player.stop()

func _fade_in_music():
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_duration)
	await tween.finished

func _fade_out_music():
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", -80, fade_duration)
	await tween.finished
	music_player.stop()

func _get_available_player() -> AudioStreamPlayer:
	for player in audio_players:
		if not player.playing:
			return player
	return audio_players[0]

func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)

func set_music_volume(volume: float):
	music_volume = clamp(volume, 0.0, 1.0)
	if music_player.playing:
		music_player.volume_db = linear_to_db(music_volume)

func set_sfx_enabled(enabled: bool):
	sfx_enabled = enabled

func set_music_enabled(enabled: bool):
	music_enabled = enabled
	if not enabled and music_player.playing:
		music_player.stop()

func stop_all():
	for player in audio_players:
		player.stop()
