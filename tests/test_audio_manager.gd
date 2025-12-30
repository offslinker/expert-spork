extends GutTest

var AudioManager = preload("res://scripts/audio_manager.gd")
var audio_manager

func before_each():
	audio_manager = AudioManager.new()
	add_child_autofree(audio_manager)
	await wait_frames(1)

func test_audio_manager_initializes():
	assert_not_null(audio_manager, "AudioManager should exist")

func test_audio_manager_creates_players():
	assert_gt(audio_manager.audio_players.size(), 0, "Should create audio players")

func test_audio_manager_creates_music_player():
	assert_not_null(audio_manager.music_player, "Should create music player")

func test_sfx_volume_set():
	audio_manager.set_sfx_volume(0.5)
	assert_eq(audio_manager.sfx_volume, 0.5, "SFX volume should be set to 0.5")

func test_sfx_volume_clamps():
	audio_manager.set_sfx_volume(1.5)
	assert_eq(audio_manager.sfx_volume, 1.0, "SFX volume should clamp to 1.0")
	
	audio_manager.set_sfx_volume(-0.5)
	assert_eq(audio_manager.sfx_volume, 0.0, "SFX volume should clamp to 0.0")

func test_music_volume_set():
	audio_manager.set_music_volume(0.7)
	assert_eq(audio_manager.music_volume, 0.7, "Music volume should be set to 0.7")

func test_music_volume_clamps():
	audio_manager.set_music_volume(1.5)
	assert_eq(audio_manager.music_volume, 1.0, "Music volume should clamp to 1.0")
	
	audio_manager.set_music_volume(-0.5)
	assert_eq(audio_manager.music_volume, 0.0, "Music volume should clamp to 0.0")

func test_sfx_enabled_toggle():
	audio_manager.set_sfx_enabled(false)
	assert_false(audio_manager.sfx_enabled, "SFX should be disabled")
	
	audio_manager.set_sfx_enabled(true)
	assert_true(audio_manager.sfx_enabled, "SFX should be enabled")

func test_music_enabled_toggle():
	audio_manager.set_music_enabled(false)
	assert_false(audio_manager.music_enabled, "Music should be disabled")
	
	audio_manager.set_music_enabled(true)
	assert_true(audio_manager.music_enabled, "Music should be enabled")

func test_play_sfx_when_disabled():
	audio_manager.set_sfx_enabled(false)
	audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	await wait_frames(1)
	var any_playing = false
	for player in audio_manager.audio_players:
		if player.playing:
			any_playing = true
			break
	assert_false(any_playing, "No sounds should play when disabled")

func test_stop_all():
	audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	await wait_frames(1)
	audio_manager.stop_all()
	await wait_frames(1)
	var any_playing = false
	for player in audio_manager.audio_players:
		if player.playing:
			any_playing = true
			break
	assert_false(any_playing, "All sounds should be stopped")
