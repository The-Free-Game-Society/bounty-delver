extends Part

@export var raycast: Area2D = null
@export var thing: Sprite2D = null

var _contacts: Array[Node2D] = []
var is_touching: bool = false


func _ready() -> void:
	super()
	raycast.body_entered.connect(_on_map_touched)
	raycast.body_exited.connect(_on_map_untouched)


func _on_map_touched(body: Node2D) -> void:
	if being_built:
		return
	if body is Terrain or (body is Grid and not body == grid):
		_contacts.push_back(body)
		if not is_touching:
			is_touching = true
			toggled = true
			_on_fired()


func _on_map_untouched(body: Node2D) -> void:
	if being_built:
		return
	if body in _contacts:
		_contacts.erase(body)
		if _contacts.is_empty():
			is_touching = false
			#_on_unfired()


func _on_fired() -> void:
	thing.position.x = 3.5
	Tweens.create_simple(thing, "position:x", -2.5, 0.5, 6, 1)
	#for part in grid.parts:
		#if part is Wheel:
			#part.mirror = !part.mirror


func _on_unfired() -> void:
	thing.position.x = -2.5
	Tweens.create_simple(thing, "position:x", 3.5, 0.5, 6, 1)


func toggle(toggle_on: bool = not toggled) -> void:
	if not toggled:
		return
	toggled = toggle_on
	if not toggled:
		_on_unfired()
	if is_touching:
		_on_fired()
		toggled = true
