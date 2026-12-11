class_name Level
extends Node2D

signal picked_up_ore

var resource_restore_fuel: int = 100
var round_resources: Dictionary[Ore, int]
var round_sell_values: Dictionary[Ore, int]
var vehicle: Vehicle

@onready var terrain: Terrain = $Terrain
@onready var camera: Camera2D = $Camera
@onready var finish_run_button: UIButton = %FinishRun


func _ready() -> void:
	GlobalRefs.level = self
	finish_run_button.pressed.connect(finish_run)

	vehicle = SceneLibrary.vehicle.instantiate()
	add_child(vehicle)
	vehicle.spawn(Vector2(200, 200), PersistentData.vehicle_grid)

	terrain.start_world(0)
	terrain.chunk_loaders.append(vehicle)


func _process(_delta: float) -> void:
	camera.position = GlobalRefs.vehicle.global_position


func add_resource(ore: Ore) -> void:
	picked_up_ore.emit()
	# TODO check if this is the intended behavior, assuming we set
	# can_restore_fuel to true for coal resource and default is false
	if resource_restore_fuel > 0 and ore.can_restore_fuel:
		vehicle.fuel = clampf(
			vehicle.fuel + resource_restore_fuel,
			0,
			vehicle.max_fuel,
		)
		if not vehicle.toggled_in_round:
			vehicle.toggle_parts_in_round(false)
	Audio.sound.pop.play()
	if round_resources.has(ore):
		round_resources[ore] += 1
	else:
		round_resources[ore] = 1
	round_sell_values[ore] = roundi(round_resources[ore] * ore.base_price)


func finish_run():
	build_report()
	SignalBus.finished_run.emit()
	SceneLoader.change_scene(SceneLoader.editor_scene)


func build_report() -> void:
	PersistentData.report = Report.new()
	for ore: Ore in round_resources.keys():
		PersistentData.report.add_item(ore, round_resources[ore], round_sell_values[ore])
		PersistentData.money += round_sell_values[ore]
	round_resources.clear()
	round_sell_values.clear()
