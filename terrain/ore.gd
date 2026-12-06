class_name Ore
extends Resource

@export var name: String
@export var health: int
@export var base_price: int
@export var noise_offset: Vector2i
@export var threshold: float
@export var depth: Vector2i
# TODO this should only be true for coal?
@export var can_restore_fuel: bool = false
@export var atlas_coords: Vector2i
@export var resource_texture: Texture2D

# This variable will likely be obsolete once the Ore type is enforced everywhere
# var id: int
