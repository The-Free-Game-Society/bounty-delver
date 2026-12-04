class_name Terrain
extends TileMapLayer

@onready var cracks_layer: TileMapLayer = $cracks
const CRACK_THRESHOLDS: Array[float] = [0.2, 0.4, 0.6, 0.8]
const CRACKS: Dictionary[float, Vector2i] = {
	0.8: Vector2i(0, 1),
	0.6: Vector2i(0, 2),
	0.4: Vector2i(0, 3),
	0.2: Vector2i(0, 4),
}

@export var safe_spot: Rect2i = Rect2i(Vector2i.ZERO, Vector2i(11, 11))
@export var world_height: int = 12
@export var chunk_loaders: Array[Node2D] = []
@export var chunk_width: int = 12
@export var view_chunks: int = 1
@export var wall_thickness: int = 1
var _loaded_chunks: Dictionary[int, bool] = {}
var _tile_w: int

# needs to be in weakest to toughest order
enum Block {
	SOIL,
	SOIL2,
	SOIL3,
	
	CLAY,
	CLAY2,
	
	STONE,
	STONE2,
	STONE3,
	STONE4,
	
	DEEPROCK,
	DEEPROCK2,
	
	DEEPSLATE,
	DEEPSLATE2,
	DEEPSLATE3,
	DEEPSLATE4,
	
	DEEPSLATE5,
	DEEPSLATE6,
	DEEPSLATE7,
	
	MAGMA,
}

const BLOCK_ATLAS: Dictionary[Block, Vector2i] = {
	Block.SOIL: Vector2i(0, 0),
	Block.SOIL2: Vector2i(1, 0),
	Block.SOIL3: Vector2i(2, 0),
	
	Block.CLAY: Vector2i(3, 0),
	Block.CLAY2: Vector2i(4, 0),
	
	Block.STONE: Vector2i(0, 1),
	Block.STONE2: Vector2i(1, 1),
	Block.STONE3: Vector2i(2, 1),
	Block.STONE4: Vector2i(3, 1),
	
	Block.DEEPROCK: Vector2i(4, 1),
	Block.DEEPROCK2: Vector2i(0, 2),
	
	Block.DEEPSLATE: Vector2i(1, 2),
	Block.DEEPSLATE2: Vector2i(2, 2),
	Block.DEEPSLATE3: Vector2i(3, 2),
	Block.DEEPSLATE4: Vector2i(4, 2),
	Block.DEEPSLATE5: Vector2i(0, 3),
	Block.DEEPSLATE6: Vector2i(1, 3),
	Block.DEEPSLATE7: Vector2i(2, 3),
	
	Block.MAGMA: Vector2i(3, 3),
}

const UNDESTRUCTIBLE: Vector2i = Vector2i(4,3)

const BLOCK_HEALTH: Dictionary[Block, float] = {
	Block.SOIL: 25,
	Block.SOIL2: 32,
	Block.SOIL3: 40,
	
	Block.CLAY: 50,
	Block.CLAY2: 65,
	
	Block.STONE: 85,
	Block.STONE2: 105,
	Block.STONE3: 125,
	Block.STONE4: 150,
	
	Block.DEEPROCK: 170,
	Block.DEEPROCK2: 200,
	
	Block.DEEPSLATE: 240,
	Block.DEEPSLATE2: 275,
	Block.DEEPSLATE3: 310,
	Block.DEEPSLATE4: 350,
	Block.DEEPSLATE5: 395,
	Block.DEEPSLATE6: 445,
	Block.DEEPSLATE7: 500,
	
	Block.MAGMA: 9999,
}

@onready var ore_layer: TileMapLayer = $ores
const ORE_ATLAS: Dictionary[StringName, Vector2i] = {
	"coal": Vector2i(12, 0),
	"iron": Vector2i(0, 0),
	"copper": Vector2i(0, 1),
	"gold": Vector2i(0, 2),
	"platinum": Vector2i(0, 3),
	"silver": Vector2i(0, 4),
	"titanium": Vector2i(0, 5),
	"zinc": Vector2i(0, 6),
	"uranium": Vector2i(0, 7),
	"emerald": Vector2i(0, 8),
	"sapphire": Vector2i(0, 9),
	"ruby": Vector2i(0, 10),
	"amethyst": Vector2i(0, 11),
	#"fossil": Vector2i(0, 12)
}
const ORE_HEALTH: Dictionary[StringName, float] = {
	"coal": 20,
	"zinc": 25,
	"copper": 30,
	"iron": 50,
	"silver": 65,
	"gold": 80,
	"platinum": 110,
	"titanium": 120,
	"uranium": 160,
	"amethyst": 85,
	"sapphire": 85,
	"emerald": 130,
	"ruby": 120,
	#"fossil": 90,
}

@export_category("Generation")
const ZONE_ENDS: Dictionary[Block, int] = {
	Block.SOIL: 5,
	Block.SOIL2: 25,
	Block.SOIL3: 50,
	
	Block.CLAY: 100,
	Block.CLAY2: 160,
	
	Block.STONE: 250,
	Block.STONE2: 340,
	Block.STONE3: 450,
	Block.STONE4: 530,
	
	Block.DEEPROCK: 600,
	Block.DEEPROCK2: 700,
	
	Block.DEEPSLATE: 800,
	Block.DEEPSLATE2: 900,
	Block.DEEPSLATE3: 1000,
	Block.DEEPSLATE4: 1100,
	Block.DEEPSLATE5: 1200,
	Block.DEEPSLATE6: 1300,
	Block.DEEPSLATE7: 1400,
}
@export var BLEND_WIDTH: int = 37
@export var _boundary_noise: FastNoiseLite = FastNoiseLite.new()
@export var _scatter_noise: FastNoiseLite = FastNoiseLite.new()

@export var _ore_noise: FastNoiseLite = FastNoiseLite.new()
var _ore_noise_offsets: Dictionary[StringName, Vector2i] = {
	"gold": Vector2i.ZERO,
	"coal": Vector2i(0, 13),
	"iron": Vector2i(0, 26),
	"copper": Vector2i(0, 39),
	"platinum": Vector2i(0, 52),
	"silver": Vector2i(0, 65),
	"titanium": Vector2i(0, 78),
	"zinc": Vector2i(0, 91),
	"uranium": Vector2i(0, 104),
	"emerald": Vector2i(0, 117),
	"sapphire": Vector2i(0, 130),
	"ruby": Vector2i(0, 143),
	"amethyst": Vector2i(0, 156),
	#"fossil": Vector2i(0, 169),
}
const ORE_DEPTH: Dictionary[StringName, Vector2i] = {
	"coal": Vector2i(0, 900),
	"zinc": Vector2i(10, 200),
	"copper": Vector2i(20, 280),
	
	"iron": Vector2i(180, 500),
	"silver": Vector2i(250, 550),
	
	"sapphire": Vector2i(320, 650),
	"amethyst": Vector2i(350, 700),
	"gold": Vector2i(400, 750),
	
	"platinum": Vector2i(600, 900),
	"ruby": Vector2i(650, 950),
	
	"titanium": Vector2i(750, 1400),
	"emerald": Vector2i(850, 1400),
	"uranium": Vector2i(1000, 1400),
	
	#"fossil": Vector2i(100, 900),
}

const ORE_THRESHOLD: Dictionary[StringName, float] = {
	"coal": 0.65,
	"zinc": 0.68,
	"copper": 0.73,
	"iron": 0.75,
	"silver": 0.77,
	"gold": 0.79,
	"sapphire": 0.80,
	"amethyst": 0.80,
	"platinum": 0.82,
	"titanium": 0.83,
	"ruby": 0.83,
	"emerald": 0.84,
	"uranium": 0.87,
	#"fossil": 0.86,
}

const CHAR_TO_ATLAS: Dictionary[StringName, Vector2i] = {
	'#': UNDESTRUCTIBLE,
	'.': Vector2i(-1, -1),
}

const SAFE_ROOM_GRID: Array[String] = [
	"###########",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"#..........",
	"###########",
]

var _damaged_blocks: Dictionary[Vector2i, float] = {}
# dictionaries, not arrays: these are membership sets, and "in" walks an array
var _broken_blocks: Dictionary[Vector2i, bool] = {}

var _damaged_ores: Dictionary[Vector2i, float] = {}
var _broken_ores: Dictionary[Vector2i, bool] = {}

var _structure_tiles: Dictionary[Vector2i, Vector2i] = {}

func _ready() -> void:
	G.terrain = self
	_tile_w = tile_set.tile_size.x

func _process(_delta: float) -> void:
	var wanted: Dictionary[int, bool] = {}
	for loader in chunk_loaders:
		if not is_instance_valid(loader):
			continue
		var center: int = int((loader.global_position.x - global_position.x) / _tile_w / scale.x / chunk_width)
		for col in range(center - view_chunks, center + view_chunks + 1):
			if col >= 0:
				wanted[col] = true
	
	for col in _loaded_chunks.keys():
		if not wanted.has(col):
			_unload_chunk(col)
	for col in wanted:
		if not _loaded_chunks.has(col):
			_load_chunk(col)

func reset_world(new_start_x: float) -> void:
	for col in _loaded_chunks.keys().duplicate():
		_unload_chunk(col)
	
	_damaged_blocks.clear()
	_damaged_ores.clear()
	_broken_blocks.clear()
	_broken_ores.clear()
	_structure_tiles.clear()
	
	global_position.x = new_start_x
	
	_stamp_structure(safe_spot.position, SAFE_ROOM_GRID)
	
	var new_seed: int = randi()
	_boundary_noise.seed = new_seed
	_scatter_noise.seed = new_seed
	_ore_noise.seed = new_seed
	
	for col in range(view_chunks):
		_load_chunk(col)

func _pick_block(x: int, y: int) -> Block:
	var depth: float = x + _boundary_noise.get_noise_2d(x, y) * BLEND_WIDTH * 0.5
	var scatter: float = (_scatter_noise.get_noise_2d(x, y) + 1.0) * 0.5
	for block in ZONE_ENDS:
		var zone_end: int = ZONE_ENDS[block] + safe_spot.end.x
		if depth < zone_end:
			return block
		elif depth < zone_end + BLEND_WIDTH:
			if scatter < lerpf(0.9, 0.1, (depth - zone_end) / BLEND_WIDTH):
				return block
			else:
				return block+1 as Block
	return Block.MAGMA

func _pick_ore(x: int, y: int) -> StringName:
	for ore in ORE_DEPTH:
		var depth_range: Vector2i = ORE_DEPTH[ore]
		var min_x: int = depth_range.x + safe_spot.end.x
		var max_x: int = depth_range.y + safe_spot.end.x
		if x < min_x or x > max_x:
			continue
		var off: Vector2i = _ore_noise_offsets[ore]
		var n: float = (_ore_noise.get_noise_2d(x + off.x, y + off.y) + 1.0) * 0.5
		if n > ORE_THRESHOLD[ore]:
			return ore
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	return ""

func _stamp_structure(origin: Vector2i, grid: Array[String]) -> void:
	for row_i in grid.size():
		var row: String = grid[row_i]
		for col_i in row.length():
			var ch: String = row[col_i]
			if ch == "~":
				continue
			var pos: Vector2i = Vector2i(origin.x + col_i, origin.y + row_i)
			_structure_tiles[pos] = CHAR_TO_ATLAS[ch]

func _load_chunk(chunk_col: int) -> void:
	var x0: int = chunk_col * chunk_width
	var x1: int = x0 + chunk_width
	for x in range(x0, x1):
		#if x < safe_spot.end.x:
			#continue
		for y in range(-(wall_thickness - 1), world_height + wall_thickness - 1):
			var pos: Vector2i = Vector2i(x, y)
			if _structure_tiles.has(pos):
				var atlas: Vector2i = _structure_tiles[pos]
				if atlas != Vector2i(-1, -1):
					set_cell(pos, 0, atlas)
				continue
			if not (pos in _broken_blocks):
				if y <= 0 or y >= world_height-1:
					set_cell(pos, 0, UNDESTRUCTIBLE)
				else:
					set_cell(pos, 0, BLOCK_ATLAS[_pick_block(x, y)])
					if pos in _damaged_blocks:
						var block: Block = BLOCK_ATLAS.find_key(get_cell_atlas_coords(pos))
						var health_ratio: float = _damaged_blocks[pos] / BLOCK_HEALTH[block]
						for threshold in CRACK_THRESHOLDS:
							if health_ratio <= threshold:
								cracks_layer.set_cell(pos, 0, CRACKS[threshold])
								break
					if not (pos in _broken_ores):
						var ore: StringName = _pick_ore(x, y)
						if ore != "":
							ore_layer.set_cell(pos, 0, ORE_ATLAS[ore])
							if pos in _damaged_ores:
								var health_ratio: float = _damaged_ores[pos] / ORE_HEALTH[ore]
								for threshold in CRACK_THRESHOLDS:
									if health_ratio <= threshold:
										cracks_layer.set_cell(pos, 0, CRACKS[threshold])
										break
	_loaded_chunks[chunk_col] = true

func _unload_chunk(chunk_col: int) -> void:
	var x0: int = chunk_col * chunk_width
	var x1: int = x0 + chunk_width
	for x in range(x0, x1):
		for y in range(-(wall_thickness - 1), world_height + wall_thickness - 1):
			var pos: Vector2i = Vector2i(x, y)
			erase_cell(pos)
			ore_layer.erase_cell(pos)
			cracks_layer.erase_cell(pos)
			
			# impermanence
			_damaged_blocks.erase(pos)
			_damaged_ores.erase(pos)
			_broken_blocks.erase(pos)
			_broken_ores.erase(pos)
			_structure_tiles.erase(pos)
	_loaded_chunks.erase(chunk_col)

signal block_broken
func hit(cell: Vector2i, damage: float) -> bool:
	var ore_atlas: Vector2i = ore_layer.get_cell_atlas_coords(cell)
	if not ore_atlas == Vector2i(-1, -1):
		var ore_key: Variant = ORE_ATLAS.find_key(ore_atlas)
		if ore_key == null:
			return false
		var ore: StringName = ore_key
		var max_health: float = ORE_HEALTH[ore]
		if cell not in _damaged_ores:
			_damaged_ores[cell] = max_health
		_damaged_ores[cell] -= damage
		var health: float = _damaged_ores[cell]
		if health <= 0:
			Audio.sound.crack.play()
			ore_layer.erase_cell(cell)
			cracks_layer.erase_cell(cell)
			_damaged_ores.erase(cell)
			_broken_ores[cell] = true
			_spawn_ore_prop(cell, ore)
			return true
		
		var health_ratio: float = health / max_health
		for threshold in CRACK_THRESHOLDS:
			if health_ratio <= threshold:
				cracks_layer.set_cell(cell, 0, CRACKS[threshold])
				return true
		cracks_layer.erase_cell(cell)
		return true # damaged, just not cracked enough to change the tile
	
	var atlas_pos: Vector2i = get_cell_atlas_coords(cell)
	if not atlas_pos == Vector2i(-1, -1):
		var block_key: Variant = BLOCK_ATLAS.find_key(atlas_pos)
		if block_key == null:
			return false
		var block: Block = block_key
		var max_health: float = BLOCK_HEALTH[block]
		if cell not in _damaged_blocks:
			_damaged_blocks[cell] = max_health
		_damaged_blocks[cell] -= damage
		var health: float = _damaged_blocks[cell]
		if health <= 0:
			Audio.sound.crack.play()
			erase_cell(cell)
			cracks_layer.erase_cell(cell)
			_damaged_blocks.erase(cell)
			_broken_blocks[cell] = true
			block_broken.emit()
			return true
		
		var health_ratio: float = health / max_health
		for threshold in CRACK_THRESHOLDS:
			if health_ratio <= threshold:
				cracks_layer.set_cell(cell, 0, CRACKS[threshold])
				return true
		cracks_layer.erase_cell(cell)
		return true # damaged, just not cracked enough to change the tile
	return false

var _tile_textures: Dictionary[TileMapLayer, Dictionary] = {}
func _get_tile_texture(layer: TileMapLayer, atlas_coords: Vector2i) -> AtlasTexture:
	if layer not in _tile_textures:
		_tile_textures[layer] = {}
	var cache: Dictionary = _tile_textures[layer]
	if atlas_coords in cache:
		return cache[atlas_coords]
	var source: TileSetAtlasSource = layer.tile_set.get_source(0) as TileSetAtlasSource
	var tile_size: Vector2i = source.texture_region_size
	var atlas_tex: AtlasTexture = AtlasTexture.new()
	atlas_tex.atlas = source.texture
	atlas_tex.region = Rect2(Vector2(atlas_coords) * Vector2(tile_size), Vector2(tile_size))
	cache[atlas_coords] = atlas_tex
	return atlas_tex

static func get_zone_length(block: Block) -> int:
	var i: = int(block)
	if i == 0:
		return ZONE_ENDS[block]
	return ZONE_ENDS[block] - ZONE_ENDS[i-1]

func world_to_tile(pos: Vector2) -> Vector2i:
	return local_to_map(to_local(pos))

signal ore_mined
const PROP: PackedScene = preload("res://prefabs/light_03.tscn")
func _spawn_ore_prop(cell: Vector2i, ore: StringName) -> void:
	ore_mined.emit()
	var prop: Prop = PROP.instantiate()
	prop.id = ore
	prop.global_position = to_global(map_to_local(cell))
	prop.pushable = false
	prop.bouncy = false
	G.level.add_child(prop)
	#prop.sprite.texture = _get_tile_texture(ore_layer, ORE_ATLAS[ore])
	prop.sprite.texture = G.RESOURCE_TEXTURE[ore]
	prop.sprite.scale = scale
	prop.shape.size = Vector2(40, 40)
	prop.button.size = Vector2(70, 70)
	prop.button.position = Vector2(-35, -35)
