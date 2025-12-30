extends Node

# Mock DiplomaticSystem for testing

var international_support: float = 50.0
var diplomatic_capital: float = 50.0

func _init():
	international_support = 50.0
	diplomatic_capital = 50.0

func add_international_support(amount: float):
	international_support += amount

func gain_diplomatic_capital(amount: float):
	diplomatic_capital += amount
