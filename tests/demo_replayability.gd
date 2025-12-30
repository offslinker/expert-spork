extends SceneTree

# Demonstration of Replayability System
# Shows how subset randomization creates variety across playthroughs

func _init():
	print("=".repeat(70))
	print("REPLAYABILITY SYSTEM DEMONSTRATION")
	print("=".repeat(70))
	print()
	
	var replayability = Node.new()
	replayability.set_script(load("res://scripts/replayability_system.gd"))
	replayability._ready()
	
	# Show system statistics
	print("System Overview:")
	print("-".repeat(70))
	var stats = replayability.get_system_stats()
	print("Content Pool Sizes:")
	for pool in stats.pool_sizes:
		print("  %s: %d items" % [pool.capitalize(), stats.pool_sizes[pool]])
	
	print("\nSelection Targets (per playthrough):")
	for pool in stats.selection_targets:
		print("  %s: %s" % [pool.capitalize(), stats.selection_targets[pool]])
	
	print("\nReplayability Metrics:")
	print("  ~%d playthroughs to see 80%% of content" % stats.estimated_playthroughs_for_80_percent)
	print("  ~%d playthroughs to see 100%% of content" % stats.estimated_playthroughs_for_100_percent)
	print()
	
	# Demonstrate variety across multiple playthroughs
	var demo = replayability.demonstrate_variety(5)
	
	print("\nReplayability Score: %.1f%% average variety" % (demo.average_variety * 100))
	print()
	
	# Generate two sample playthroughs to compare
	print("=".repeat(70))
	print("DETAILED COMPARISON: Two Random Playthroughs")
	print("=".repeat(70))
	print()
	
	replayability.set_seed(12345)
	var playthrough1 = replayability.generate_playthrough_content("normal")
	
	replayability.set_seed(67890)
	var playthrough2 = replayability.generate_playthrough_content("normal")
	
	print("Playthrough A (Seed: 12345):")
	print("  Traits available: %d" % playthrough1.traits.size())
	print("  Events possible: %d" % playthrough1.events.size())
	print("  Challenges: %d" % playthrough1.challenges.size())
	
	print("\nPlaythrough B (Seed: 67890):")
	print("  Traits available: %d" % playthrough2.traits.size())
	print("  Events possible: %d" % playthrough2.events.size())
	print("  Challenges: %d" % playthrough2.challenges.size())
	
	var variety = replayability.calculate_variety_score(playthrough1, playthrough2)
	print("\nContent Difference: %.1f%%" % (variety * 100))
	print()
	
	print("=".repeat(70))
	print("CONCLUSION")
	print("=".repeat(70))
	print()
	print("The replayability system ensures high variety by:")
	print("1. Selecting random subsets from large content pools")
	print("2. Maintaining balanced distribution across categories")
	print("3. Using difficulty settings to adjust challenge count")
	print("4. Supporting reproducible playthroughs via seeds")
	print()
	print("Result: Each playthrough offers a unique experience,")
	print("encouraging multiple runs to discover all content.")
	print()
	print("=".repeat(70))
	
	replayability.free()
	quit()
