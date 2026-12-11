class_name Item
extends Resource

@export var name: String
@export var texture: Texture2D
@export var tooltip: String
@export var scene: PackedScene
@export var occupied_cells: Array[Vector2i] = []
