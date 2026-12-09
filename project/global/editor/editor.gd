extends Node2D

# though it is a scene, this autoload is completely abstract

enum Mode {
	PLACING_PARTS,
	CONNECTING_GROUPS,
	RUNNING,
	REPORTING,
	UPGRADING,
}

var current_grid: Grid = null
var grids: Array[Grid] = []

const CELL_TEXTURE_SIZE: int = 80

var cells_hint: Sprite2D = null

@export var _modes: Dictionary[Mode, EditorMode] = {}

var editor_mode: EditorMode = null


func _ready() -> void:
	SignalBus.finished_run.connect(finish_run)
	editor_mode = _modes[current_mode]
	_setup.call_deferred()


func _setup() -> void:
	_enter_mode(false)
	entered.emit(current_mode)


signal started_building
signal finished_building
signal entered(mode: Mode)
signal exited(mode: Mode)

var current_mode: Mode = Mode.PLACING_PARTS:
	set(v):
		if v != current_mode:
			var was_editing: bool = editor_mode.is_editing
			editor_mode.exit()
			exited.emit(current_mode)
			current_mode = v
			editor_mode = _modes[v]
			_enter_mode(was_editing)
			entered.emit(current_mode)


func _enter_mode(was_editing: bool) -> void:
	if editor_mode.is_editing != was_editing:
		if editor_mode.is_editing:
			current_grid.parts_updated.connect(update_gui)
			current_grid.toggle_parts(true)
			GlobalRefs.terrain.reset_world(current_grid.global_position.x - 25)
			started_building.emit()
		else:
			current_grid.parts_updated.disconnect(update_gui)
			current_grid.toggle_parts(false)
			finished_building.emit()
	editor_mode.enter()
	update_gui()


func is_editing() -> bool:
	return editor_mode.is_editing


signal failed_fighting


func start_run() -> void:
	if current_mode != Mode.PLACING_PARTS and current_mode != Mode.CONNECTING_GROUPS:
		return
	if not current_grid.is_fully_connected():
		failed_fighting.emit()
		return
	current_mode = Mode.RUNNING


func finish_run() -> void:
	# FIXME remove when SceneLoader gets implemented
	await get_tree().process_frame
	current_mode = Mode.REPORTING


func back_to_building() -> void:
	current_mode = Mode.PLACING_PARTS


func open_upgrades() -> void:
	current_mode = Mode.UPGRADING


func edit_groups_toggle() -> void:
	match current_mode:
		Mode.PLACING_PARTS:
			current_mode = Mode.CONNECTING_GROUPS
		Mode.CONNECTING_GROUPS:
			current_mode = Mode.PLACING_PARTS


func on_part_pressed(part: Part) -> void:
	editor_mode.on_part_pressed(part)


func show_level() -> void:
	GlobalRefs.skill_tree_camera.enabled = false
	GlobalRefs.skill_tree_layer.hide()
	GlobalRefs.level.show()
	GlobalRefs.level_camera.enabled = true


func show_skill_tree() -> void:
	GlobalRefs.level_camera.enabled = false
	GlobalRefs.level.hide()
	GlobalRefs.skill_tree_layer.show()
	GlobalRefs.skill_tree_camera.enabled = true


@export var pick_grid_by_camera: bool = false


func _process(_delta: float) -> void:
	if not pick_grid_by_camera:
		return
	if editor_mode.is_editing:
		return
	_pick_current_grid()


const MIN_VISIBILITY: float = 0.5 # threshold either coverage measure must pass
const CENTER_WEIGHT: float = 0.25 # tiebreaker strength between qualifying grids
const HYSTERESIS: float = 0.01 # stickiness of the current grid (only for camera micromovements bugging system out)


func _pick_current_grid() -> void:
	var view: Rect2 = _camera_view_rect()
	var view_center: Vector2 = view.get_center()
	var view_area: float = view.get_area()
	var best: Grid = null
	var best_score: float = -1.0
	for grid in grids:
		var wr: Rect2 = grid.world_rect()
		var grid_area: float = wr.get_area()
		if grid_area <= 0.0:
			continue
		var inter: Rect2 = view.intersection(wr)
		var inter_area: float = inter.get_area()
		if inter_area <= 0.0:
			continue
		var grid_coverage: float = inter_area / grid_area
		var screen_coverage: float = inter_area / view_area
		var visibility: float = maxf(grid_coverage, screen_coverage)
		if grid == current_grid:
			visibility += HYSTERESIS
		if visibility < MIN_VISIBILITY:
			continue
		var dist: float = inter.get_center().distance_to(view_center)
		var max_dist: float = view.size.length() * 0.5  # half-diagonal = farthest possible
		var centered: float = 1.0 - clampf(dist / max_dist, 0.0, 1.0)
		var score: float = visibility + centered * CENTER_WEIGHT
		if score > best_score:
			best_score = score
			best = grid
	set_current_grid(best)


func _camera_view_rect() -> Rect2:
	var size: Vector2 = get_viewport_rect().size / GlobalRefs.level_camera.zoom
	return Rect2(GlobalRefs.level_camera.get_screen_center_position() - size * 0.5, size)


func set_current_grid(g: Grid) -> void:
	if g == current_grid:
		return
	current_grid = g
	update()
	update_gui()


func update() -> void:
	if current_grid and cells_hint:
		cells_hint.scale = current_grid.block_size_v / CELL_TEXTURE_SIZE
		cells_hint.global_position = current_grid.global_position + (current_grid.block_size_v * Vector2(current_grid.rect.size) / 2 + current_grid.block_size_v * Vector2(current_grid.rect.position) - current_grid.block_size_v / 2)
		cells_hint.region_rect = Rect2(
			Vector2.ZERO,
			current_grid.block_size_v * Vector2(current_grid.rect.size) * (CELL_TEXTURE_SIZE / current_grid.block_size),
		)


var _gui_modes: Dictionary[CanvasItem, Array] = {}
var _gui_conditions: Dictionary[CanvasItem, Callable] = {}
var _gui_shown: Dictionary[CanvasItem, bool] = {}


func show_in(
	node: CanvasItem,
	modes: Array[Editor.Mode],
	additional_condition: Callable = Callable(),
) -> void:
	_gui_modes[node] = modes
	_gui_conditions[node] = additional_condition
	_gui_shown[node] = false
	node.tree_exiting.connect(_forget_gui.bind(node))
	node.hide()


func _forget_gui(node: CanvasItem) -> void:
	_gui_modes.erase(node)
	_gui_conditions.erase(node)
	_gui_shown.erase(node)


func has_grid() -> bool:
	return current_grid != null


func has_parts() -> bool:
	return current_grid != null and not current_grid.parts.is_empty()


func update_gui() -> void:
	for i in _gui_modes:
		_update_gui_node(i)


func _update_gui_node(node: CanvasItem) -> void:
	var wanted: bool = _gui_modes[node].has(current_mode)
	if wanted and _gui_conditions[node].is_valid():
		wanted = _gui_conditions[node].call()
	if wanted == _gui_shown[node]:
		return
	_gui_shown[node] = wanted
	if wanted:
		if node.has_method("appear"):
			node.appear()
		node.show()
		return
	if node.has_method("disappear"):
		await node.disappear()
	if _gui_shown[node]:
		return
	node.hide()
