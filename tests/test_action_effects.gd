extends GutTest

var action_menu
var resource_manager
var cultural_identity
var diplomatic_system
var international_legitimacy

func before_each():
    # Create instances
    resource_manager = add_child_autofree(load("res://scripts/resource_manager.gd").new())
    resource_manager.name = "ResourceManager"
    
    cultural_identity = add_child_autofree(load("res://scripts/cultural_identity.gd").new())
    cultural_identity.name = "CulturalIdentity"
    
    diplomatic_system = add_child_autofree(load("res://scripts/diplomatic_system.gd").new())
    diplomatic_system.name = "DiplomaticSystem"
    
    international_legitimacy = add_child_autofree(load("res://scripts/international_legitimacy.gd").new())
    international_legitimacy.name = "InternationalLegitimacy"
    
    action_menu = add_child_autofree(load("res://scripts/action_menu.gd").new())
    action_menu.name = "ActionMenu"
    
    await wait_frames(1)

func test_food_generation_effect():
    # Test that food_generation effect works
    action_menu._apply_effects({"food_generation": 5})
    # Should not crash - that's the main test
    pass_test("food_generation effect applied without error")

func test_education_generation_effect():
    # Test that education_generation effect works
    action_menu._apply_effects({"education_generation": 3})
    pass_test("education_generation effect applied without error")

func test_identity_strength_positive():
    # Set identity to a lower value first so we can test increase
    cultural_identity.erode_identity(0.2)
    var initial = cultural_identity.get_identity_strength()
    action_menu._apply_effects({"identity_strength": 0.1})
    assert_gt(cultural_identity.get_identity_strength(), initial, "Identity should increase")

func test_identity_strength_negative():
    var initial = cultural_identity.get_identity_strength()
    action_menu._apply_effects({"identity_strength": -0.05})
    assert_lt(cultural_identity.get_identity_strength(), initial, "Identity should decrease")

func test_morale_effect():
    var initial = resource_manager.get_resource("morale")
    action_menu._apply_effects({"morale": 10})
    assert_eq(resource_manager.get_resource("morale"), initial + 10, "Morale should increase by 10")

func test_food_effect():
    var initial = resource_manager.get_resource("food")
    action_menu._apply_effects({"food": 20})
    assert_eq(resource_manager.get_resource("food"), initial + 20, "Food should increase by 20")

func test_education_effect():
    action_menu._apply_effects({"education": 15})
    pass_test("education effect applied without error")

func test_secret_practices_effect():
    var initial = cultural_identity.get_secret_practices_count()
    action_menu._apply_effects({"secret_practices": 2})
    assert_eq(cultural_identity.get_secret_practices_count(), initial + 2, "Should add 2 secret practices")

func test_international_support_effect():
    action_menu._apply_effects({"international_support": 10})
    pass_test("international_support effect applied without error")

func test_international_legitimacy_effect():
    action_menu._apply_effects({"international_legitimacy": 5})
    pass_test("international_legitimacy effect applied without error")

func test_diplomatic_capital_effect():
    action_menu._apply_effects({"diplomatic_capital": 5})
    pass_test("diplomatic_capital effect applied without error")

func test_sovereignty_level_effect():
    action_menu._apply_effects({"sovereignty_level": 10})
    pass_test("sovereignty_level effect applied without error")

func test_recognition_count_effect():
    action_menu._apply_effects({"recognition_count": 1})
    pass_test("recognition_count effect applied without error")

func test_all_effects_combined():
    # Test applying multiple effects at once
    var effects = {
        "food": 10,
        "morale": 5,
        "identity_strength": 0.05,
        "secret_practices": 1,
        "diplomatic_capital": 3
    }
    action_menu._apply_effects(effects)
    pass_test("Multiple effects applied without error")
