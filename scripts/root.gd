extends Node

enum GameState { MENU, PLAYING, PAUSED }

var current_state: GameState = GameState.MENU
var main_menu_scene = preload("res://scenes/main_menu.tscn")
var game_scene = preload("res://scenes/main.tscn")

var main_menu
var game
var audio_manager
var localization_manager
var settings_menu

func _ready():
	_setup_localization_manager()
	_setup_audio_manager()
	_setup_settings_menu()
	show_main_menu()

func _setup_localization_manager():
	localization_manager = preload("res://scripts/localization_manager.gd").new()
	add_child(localization_manager)

func _setup_audio_manager():
	audio_manager = preload("res://scripts/audio_manager.gd").new()
	add_child(audio_manager)
	await get_tree().process_frame
	audio_manager.play_music(audio_manager.MusicTrack.MENU)

func _setup_settings_menu():
	var settings_scene = preload("res://scenes/settings_menu.tscn")
	settings_menu = settings_scene.instantiate()
	add_child(settings_menu)
	settings_menu.setup(localization_manager, audio_manager)

func show_main_menu():
	if game:
		game.queue_free()
		game = null
	
	main_menu = main_menu_scene.instantiate()
	add_child(main_menu)
	main_menu.set_audio_manager(audio_manager)
	main_menu.set_settings_menu(settings_menu)
	main_menu.start_game_pressed.connect(_on_start_game)
	main_menu.load_game_pressed.connect(_on_load_game)
	main_menu.quit_game_pressed.connect(_on_quit_game)
	current_state = GameState.MENU
	audio_manager.play_music(audio_manager.MusicTrack.MENU)

func start_game():
	if main_menu:
		main_menu.queue_free()
		main_menu = null
	
	game = game_scene.instantiate()
	add_child(game)
	
	# Initialize modding system before other systems use data
	var modding_system = game.get_node_or_null("ModdingSystem")
	var mod_loader = game.get_node_or_null("ModLoader")
	var data_loader = game.get_node_or_null("DataLoader")
	
	if modding_system and mod_loader and data_loader:
		# Connect DataLoader to ModdingSystem
		data_loader.set_modding_system(modding_system)
		
		# Load mods before loading core data
		print("Loading mods...")
		mod_loader.setup(modding_system, data_loader)
		mod_loader.discover_and_load_mods()
		
		# Now load all data (core + mods)
		data_loader.load_all_data()
		print("All game data loaded")
	
	var pause_menu = game.get_node_or_null("PauseMenu")
	var game_settings_menu = game.get_node_or_null("SettingsMenu")
	
	if pause_menu and game_settings_menu:
		pause_menu.set_settings_menu(game_settings_menu)
		game_settings_menu.setup(localization_manager, audio_manager)
	
	if pause_menu:
		pause_menu.main_menu_pressed.connect(_on_return_to_main_menu)
	
	var stage_manager = game.get_node_or_null("StageManager")
	if stage_manager:
		stage_manager.stage_changed.connect(_on_stage_changed)
		_on_stage_changed(stage_manager.get_current_stage())
	
	# Set up tutorial system
	var tutorial_system = game.get_node_or_null("TutorialSystem")
	var tutorial_popup = game.get_node_or_null("TutorialPopup")
	if tutorial_system and tutorial_popup:
		tutorial_popup.set_tutorial_system(tutorial_system)
		# Show initial tutorials after a brief delay
		await get_tree().create_timer(0.5).timeout
		tutorial_system.show_tutorial("game_start")
	
	current_state = GameState.PLAYING

func _on_stage_changed(stage: int):
	match stage:
		0:
			audio_manager.play_music(audio_manager.MusicTrack.GENESIS)
			# Show Genesis tutorials
			if game:
				var tutorial_system = game.get_node_or_null("TutorialSystem")
				if tutorial_system:
					tutorial_system.show_stage_tutorials(0)
		1:
			audio_manager.play_music(audio_manager.MusicTrack.COLONIAL)
			# Show Colonial tutorials
			if game:
				var tutorial_system = game.get_node_or_null("TutorialSystem")
				if tutorial_system:
					tutorial_system.show_stage_tutorials(1)
		2:
			audio_manager.play_music(audio_manager.MusicTrack.LIBERATION)
			# Show Liberation tutorials
			if game:
				var tutorial_system = game.get_node_or_null("TutorialSystem")
				if tutorial_system:
					tutorial_system.show_stage_tutorials(2)

func _on_start_game():
	print("Starting new game...")
	start_game()

func _on_load_game():
	print("Loading game...")
	start_game()
	
	# Wait for game to be fully instantiated
	await get_tree().process_frame
	await get_tree().process_frame
	
	if game:
		var game_manager = game.get_node_or_null("GameManager")
		if game_manager:
			# Try to load autosave first
			var save_system = game.get_node_or_null("SaveSystem")
			if save_system and save_system.has_autosave():
				game_manager.load_game("autosave")
			else:
				# Try quicksave
				game_manager.load_game("quicksave")

func _on_quit_game():
	print("Quitting game...")
	get_tree().quit()

func _on_return_to_main_menu():
	print("Returning to main menu...")
	show_main_menu()
