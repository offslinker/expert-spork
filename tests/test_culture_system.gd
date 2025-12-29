extends GutTest

var culture_system

func before_each():
	culture_system = load("res://scripts/culture_system.gd").new()
	add_child_autofree(culture_system)

func test_initialization():
	assert_gt(culture_system.available_traits.size(), 0, "Should have default traits")
	assert_gt(culture_system.available_practices.size(), 0, "Should have default practices")

func test_acquire_trait():
	var success = culture_system.acquire_trait("ancestral_wisdom")
	assert_true(success, "Should successfully acquire trait")
	assert_true("ancestral_wisdom" in culture_system.acquired_traits, "Trait should be in acquired list")

func test_duplicate_trait_acquisition():
	culture_system.acquire_trait("ancestral_wisdom")
	var success = culture_system.acquire_trait("ancestral_wisdom")
	assert_false(success, "Should not acquire same trait twice")

func test_adopt_practice():
	var success = culture_system.adopt_practice("harvest_rituals")
	assert_true(success, "Should successfully adopt practice")
	assert_true("harvest_rituals" in culture_system.adopted_practices, "Practice should be in adopted list")

func test_trait_bonus_calculation():
	culture_system.acquire_trait("ancestral_wisdom")  # education +0.15
	var bonus = culture_system.get_total_bonus("education")
	assert_almost_eq(bonus, 0.15, 0.01, "Education bonus should be 0.15")

func test_practice_bonus_calculation():
	culture_system.adopt_practice("harvest_rituals")  # food +0.1, morale +0.05
	var food_bonus = culture_system.get_total_bonus("food")
	var morale_bonus = culture_system.get_total_bonus("morale")
	assert_almost_eq(food_bonus, 0.1, 0.01, "Food bonus should be 0.1")
	assert_almost_eq(morale_bonus, 0.05, 0.01, "Morale bonus should be 0.05")

func test_combined_bonuses():
	culture_system.acquire_trait("artisan_tradition")  # morale +0.1
	culture_system.adopt_practice("sacred_groves")  # morale +0.15
	var total_morale = culture_system.get_total_bonus("morale")
	assert_almost_eq(total_morale, 0.25, 0.01, "Combined morale bonus should be 0.25")

func test_get_available_for_stage():
	var genesis_traits = culture_system.get_available_traits_for_stage(0)
	assert_gt(genesis_traits.size(), 0, "Should have traits available for Genesis stage")

func test_trait_signal_emitted():
	watch_signals(culture_system)
	culture_system.acquire_trait("ancestral_wisdom")
	assert_signal_emitted(culture_system, "trait_acquired")

func test_practice_signal_emitted():
	watch_signals(culture_system)
	culture_system.adopt_practice("harvest_rituals")
	assert_signal_emitted(culture_system, "practice_adopted")
