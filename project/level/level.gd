class_name Level
extends Node

signal picked_up_ore

var resource_restore_fuel: int = 100
var round_resources: Dictionary[Ore, int]
var round_sell_values: Dictionary[Ore, int]


func _ready() -> void:
	GlobalRefs.level = self
	SignalBus.finished_run.connect(start_reporting)


func add_resource(ore: Ore) -> void:
	picked_up_ore.emit()
	# TODO check if this is the intended behavior, assuming we set
	# can_restore_fuel to true for coal resource and default is false
	if resource_restore_fuel > 0 and ore.can_restore_fuel:
		Editor.current_grid.fuel = clampf(
			Editor.current_grid.fuel + resource_restore_fuel,
			0,
			Editor.current_grid.max_fuel,
		)
		if not Editor.current_grid.toggled_in_round:
			Editor.current_grid.toggle_parts_in_round(false)
	Audio.sound.pop.play()
	if round_resources.has(ore):
		round_resources[ore] += 1
	else:
		round_resources[ore] = 1
	round_sell_values[ore] = roundi(round_resources[ore] * ore.base_price)


func start_reporting() -> void:
	PersistentData.report = Report.new()
	for ore: Ore in round_resources.keys():
		PersistentData.report.add_item(ore, round_resources[ore], round_sell_values[ore])
		PersistentData.money += round_sell_values[ore]
	round_resources.clear()
	round_sell_values.clear()
