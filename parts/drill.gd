extends Part

@export var breaker: Breaker = null
@export var drilling_bit: Sprite2D = null
@export var cooldown_percentage: int = 100
@export var fuel_percentage: int = 100
@export var power_percentage: int = 100

var _orig_damage: float = 0
var _orig_cd: float = 0
var _orig_fuel: float = 0
var _speed_tween: Tween = null
var _scroll_speed: float = 0.0
var _target_speed: float = 0.0


func _ready() -> void:
	super()
	_orig_damage = breaker.damage
	_orig_cd = breaker.cooldown
	_orig_fuel = fuel_coeff
	breaker.request_used.connect(_try_use_breaker)
	drilling_bit.material = drilling_bit.material.duplicate()
	drilling_bit.material.set_shader_parameter("scroll_speed", 0)


func _process(delta: float) -> void:
	super(delta)
	if _scroll_speed != 0.0:
		var scroll_offset: float = drilling_bit.material.get_shader_parameter("scroll_offset")
		drilling_bit.material.set_shader_parameter(
			"scroll_offset",
			scroll_offset + _scroll_speed * delta,
		)


func _try_use_breaker() -> void:
	if _drain_fuel():
		breaker.use()


func toggle(toggle_on: bool = not toggled) -> void:
	super(toggle_on)
	if toggle_on:
		_set_scroll_speed(2 + 2 * (1 - (cooldown_percentage / 100.0)))
	else:
		_set_scroll_speed(0)
	fuel_coeff = _orig_fuel * (fuel_percentage / 100.0)
	breaker.damage = _orig_damage * (power_percentage / 100.0)
	breaker.cooldown = _orig_cd * (cooldown_percentage / 100.0)
	breaker.toggle(toggle_on)


func _set_scroll_speed(target: float) -> void:
	var current: float = _scroll_speed
	_target_speed = target
	if _speed_tween:
		_speed_tween.kill()
	_speed_tween = create_tween()
	_speed_tween.tween_method(_apply_scroll_speed, current, target, 1)


func _apply_scroll_speed(speed: float) -> void:
	_scroll_speed = speed
