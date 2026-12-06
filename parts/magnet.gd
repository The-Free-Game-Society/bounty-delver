extends Part

@export var area: Area2D = null
@export var collider: CollisionShape2D = null
@export var radius: int = 3
@export var fuel_percentage: int = 100

var _props: Array[Prop] = []
var _orig_r: int = 0
var _orig_fuel: float = 0


func _ready() -> void:
	super()
	_orig_r = roundi((collider.shape.radius - 25) / 50)
	_orig_fuel = fuel_coeff
	area.collision_layer = 0
	if toggled:
		area.collision_mask = 8
	else:
		area.collision_mask = 0
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is Prop and body.attractable:
		_props.push_back(body)
		if not body.tree_exiting.is_connected(_cleanup):
			body.tree_exiting.connect(_cleanup.bind(body))
		_attract()


func _on_body_exited(body: Node2D) -> void:
	if body is Prop and body in _props:
		body.tree_exiting.disconnect(_cleanup)
		_props.erase(body)


func _attract() -> void:
	if not _drain_fuel():
		return
	for i in _props:
		if is_instance_valid(i):
			i.target = self
			i.make_ghost()
	_props.clear()


func _cleanup(prop: Prop) -> void:
	_props.erase(prop)


func toggle(toggle_on: bool = not toggled) -> void:
	super(toggle_on)
	if toggle_on:
		area.collision_mask = 8
		_attract()
	else:
		area.collision_mask = 0
	collider.shape.radius = 25 + radius * 50
	fuel_coeff = _orig_fuel * (fuel_percentage / 100.0)
