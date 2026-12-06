extends Node

@onready var tree: SceneTree = get_tree()
@onready var level: CanvasLayer = tree.current_scene.get_node("level")
@onready var level_camera: MapCamera2D = tree.current_scene.get_node("utils/camera")
@onready var skill_tree_layer: CanvasLayer = tree.current_scene.get_node("skill_tree")
@onready var skill_tree_camera: MapCamera2D = skill_tree_layer.get_node("camera")
@onready var utils: CanvasLayer = tree.current_scene.get_node("utils")

var inventory: Inventory = null
var terrain: Terrain = null
var mouse: Node2D = null
var camera: Camera2D = null
var skill_tree: SkillTree = null
var report: Report = null


func start_reporting() -> void:
	report.clear()
	for i in round_resources:
		report.add_item(i, round_resources[i], round_sell_values[i])
		money += round_sell_values[i]
	round_resources.clear()
	round_sell_values.clear()


const RESOURCE_TEXTURE: Dictionary[StringName, Texture2D] = {
	"coal": preload("res://art/coal.png"),
	"zinc": preload("res://art/zinc.png"),
	"copper": preload("res://art/copper.png"),
	"iron": preload("res://art/iron.png"),
	"silver": preload("res://art/silver.png"),
	"gold": preload("res://art/gold.png"),
	"platinum": preload("res://art/platinum.png"),
	"titanium": preload("res://art/titanium.png"),
	"uranium": preload("res://art/uranium.png"),
	"amethyst": preload("res://art/amethyst.png"),
	"sapphire": preload("res://art/sapphire.png"),
	"emerald": preload("res://art/emerald.png"),
	"ruby": preload("res://art/ruby.png"),
	# "fossil": preload("res://art/fossil.png"),
}
const BASE_PRICE: Dictionary[StringName, int] = {
	"coal": 30,
	"zinc": 40,
	"copper": 50,
	"iron": 60,
	"silver": 80,
	"gold": 100,
	"platinum": 120,
	"titanium": 150,
	"uranium": 280,
	"amethyst": 110,
	"sapphire": 120,
	"emerald": 175,
	"ruby": 160,
	# "fossil": 220,
}

#upgrades
#var drill_power_percentage: int = 100
#var drill_cooldown_percentage: int = 100
#var drill_fuel_percentage: int = 100

#var magnet_radius: int = 2
#var magnet_fuel_percentage: int = 100

#var fuel_capacity: float = 1000
#var resource_sell_percentage: int = 100

#var wheel_fuel_percentage: int = 100
#var wheel_speed_percentage: int = 100

var money: int = 0
var round_resources: Dictionary[StringName, int]
var round_sell_values: Dictionary[StringName, int]

signal tutorial_changed

var tutorial: bool = true:
	set(v):
		if v != tutorial:
			tutorial = v
			tutorial_changed.emit()

signal picked_up

var coal_restore_fuel: int = 100


func add_resource(id: StringName) -> void:
	picked_up.emit()
	if coal_restore_fuel > 0 and id == "coal":
		Editor.current_grid.fuel = clampf(
			Editor.current_grid.fuel + coal_restore_fuel,
			0,
			Editor.current_grid.max_fuel,
		)
		if not Editor.current_grid.toggled_in_round:
			Editor.current_grid.toggle_parts_in_round(false)
	Audio.sound.pop.play()
	if id in round_resources:
		round_resources[id] += 1
	else:
		round_resources[id] = 1
	round_sell_values[id] = roundi(round_resources[id] * BASE_PRICE[id])


signal buy_success
signal buy_failed


func try_spend_money(amount: int = 0) -> bool:
	if money >= amount:
		money -= amount
		buy_success.emit()
		return true
	else:
		buy_failed.emit()
		return false


func _ready() -> void:
	Timers.create_timer("autosave", 120, fast_save, true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup.call_deferred()


func _setup() -> void:
	if _load():
		_apply_save()
		buy_success.emit()
	else:
		inventory.add_item("wheel", 2)
		inventory.add_item("drill", 2)
		inventory.add_item("structure", 5)
		#inventory.add_item("magnet", 11)
		#inventory.add_item("construction", 33)
		#inventory.add_item("piston", 33)
		#inventory.add_item("sticky_wheel", 33)
		#inventory.add_item("wide_drill", 33)
		#inventory.add_item("big_drill", 33)
		#inventory.add_item("fuel_tank_t1", 33)
		#inventory.add_item("fuel_tank_t2", 33)

		#inventory.add_item("cannon", 10)
		#inventory.add_item("engine", 3)


const SAVE_PATH: String = "user://save.data"

var save: Dictionary[StringName, Variant] = {
	"money": 0,
	"tutorial": true,
	"upgrades": {},
	"inventory": {},
	"contraption": [],
}


func _save() -> bool:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error(str(FileAccess.get_open_error()))
		return false
	file.store_var(save)
	file.close()
	return true


func _load() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error(str(FileAccess.get_open_error()))
		return false
	save = file.get_var()
	return true


func _build_save() -> void:
	save["money"] = money
	save["tutorial"] = tutorial
	#save["upgrades"] = skill_tree.upgrades_levels
	save["inventory"] = inventory.items_amounts
	var parts_to_store: Array[Dictionary] = []
	for i in Editor.current_grid.get_children():
		if i is Part:
			var new_part: Dictionary[StringName, Variant] = {
				"id": i.id,
				"rot": i.target_rotation,
			}
			if i.being_built:
				if i.grabbed:
					new_part["pos"] = Editor.current_grid.to_local(i.before_dragging_position)
				else:
					new_part["pos"] = Editor.current_grid.to_local(i.target_position)
			else:
				new_part["pos"] = Editor.current_grid.to_local(i.global_position)
			parts_to_store.append(new_part)
	save["contraption"] = parts_to_store


func _apply_save() -> void:
	money = save["money"]
	tutorial = save["tutorial"]
	#var saved_upg: Dictionary[StringName, int] = save.get("upgrades", {})
	#for i in saved_upg:
		#skill_tree.set_skill(i, saved_upg[i])
		#var upg: SkillNode = skill_tree.get_node_or_null(NodePath(i))
		#if upg:
			#if upg.upgrade_variable:
				#set(upg.upgrade_variable, get(upg.upgrade_variable)+upg.level*upg.rate)
	var saved_inv: Dictionary[StringName, int] = save.get("inventory", {})
	for i in saved_inv:
		inventory.set_item(i, saved_inv[i])
	var saved_contraption: Array = save.get("contraption", [])
	for i in saved_contraption:
		var new_id: StringName = i["id"]
		var new_pos: Vector2 = i["pos"]
		var new_rot: float = i["rot"]
		var new_part: Part = inventory.PARTS[new_id].instantiate()
		new_part.position = new_pos
		new_part.global_rotation = new_rot
		new_part.grid = Editor.current_grid
		new_part.auto_place = true
		Editor.current_grid.add_child.call_deferred(new_part, true)
		new_part.removing.connect(inventory.add_item.bind(new_id))


signal fast_saved


func fast_save() -> void:
	_build_save()
	if _save():
		fast_saved.emit()


func text_shake(original_text: String) -> String:
	return "[right][color=#ff3b3b][shake rate=25 level=20]%s[/shake][/color][/right]" % original_text


const THRESHOLDS: Dictionary[int, String] = {
	1_000_000_000_000: "T",
	1_000_000_000: "B",
	1_000_000: "M",
	1_000: "K",
}


func compact(number: int, symbol_limit: int = 4) -> String:
	if str(number).length() <= symbol_limit:
		return str(number)
	for threshold in THRESHOLDS:
		if number < threshold:
			continue
		var value: float = float(number) / float(threshold)
		var suffix: String = THRESHOLDS[threshold]
		for decimal_places in range(3, -1, -1):
			var formatted: String
			if decimal_places == 0:
				formatted = str(int(floor(value))) + suffix
			else:
				var factor: float = pow(10.0, decimal_places)
				var truncated: float = floor(value * factor) / factor
				formatted = (("%." + str(decimal_places) + "f") % truncated).rstrip("0").rstrip(".") + suffix
			if formatted.length() <= symbol_limit:
				return formatted
	return str(number).left(symbol_limit)


func with_separators(number: int, separator: String = ",") -> String:
	var digits: String = str(number)
	var result: String = ""
	var count: int = 0

	for i in range(digits.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			result = separator + result
		result = digits[i] + result
		count += 1

	return result


const SPAWN_RECT: Rect2 = Rect2(
	Vector2(960, 95),
	Vector2(400, 350)
)
const DIAGONAL: float = 551
const CENTER: Vector2 = Vector2(480, 270)
const SCREEN: Rect2 = Rect2(
	Vector2.ZERO,
	Vector2(960, 540)
)
const PREFABS: Dictionary[StringName, PackedScene] = {
	"fast_bullet": preload("res://prefabs/fast_bullet.tscn"),
	"cannonball": preload("res://prefabs/cannonball.tscn"),
	"large_bullet": preload("res://prefabs/large_bullet.tscn"),
	"pickaxing": preload("res://prefabs/pickaxing.tscn"),
	"hammer": preload("res://prefabs/hammer.tscn"),
	"blast": preload("res://prefabs/blast.tscn"),
}


func spawn1(
	scene: PackedScene,
	new_position: Vector2 = random_rect_point(),
	new_rotation: float = 0,
	parent: Node = level,
) -> Node2D:
	var instance: Node2D = scene.instantiate()
	instance.global_position = new_position
	instance.global_rotation = new_rotation
	parent.add_child.call_deferred(instance, true)
	return instance


func spawn(
	prefab: StringName,
	new_position: Vector2 = random_rect_point(),
	new_rotation: float = 0,
	parent: Node = level,
) -> Node2D:
	return spawn1(PREFABS[prefab], new_position, new_rotation, parent)


func is_in_any_group(node: Node, groups: Array[StringName]) -> bool:
	if node == null:
		return false
	if groups.is_empty():
		return false
	for group_name in groups:
		if node.is_in_group(group_name):
			return true
	return false


func random_circle_point(
	radius: float = DIAGONAL,
	max_radius: float = radius,
	position: Vector2 = CENTER,
) -> Vector2:
	var angle: float = randf_range(0.0, TAU)
	var distance: float = sqrt(randf_range(
		radius * radius,
		max_radius * max_radius
	))
	return position + Vector2(
		cos(angle) * distance,
		sin(angle) * distance
	)


func random_rect_point(rect: Rect2 = SCREEN, position = Vector2.ZERO) -> Vector2:
	return position + Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)
