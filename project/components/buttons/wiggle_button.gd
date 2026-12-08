class_name WiggleButton
extends UIButton

@export var fade: bool = true
@export var time_coeff: float = 10
@export var x_coeff: float = 2
@export var y_coeff: float = 0

var _origin_x: float = 0.0
var _origin_y: float = 0.0
var _hovered: bool = false
var _time: float = 0


func _ready() -> void:
	super()
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	if fade:
		modulate = Color(0.5, 0.5, 0.5, 0.25)
	if _panel:
		_origin_x = _panel.position.x
		_origin_y = _panel.position.y


func _process(delta: float) -> void:
	if not _hovered or not _panel:
		return
	_time += delta * time_coeff
	if x_coeff:
		_panel.position.x = _origin_x + sin(_time) * x_coeff
	if y_coeff:
		_panel.position.y = _origin_y + sin(_time) * y_coeff


func _on_mouse_entered() -> void:
	_hovered = true
	modulate = Color.WHITE


func _on_mouse_exited() -> void:
	_time = 0
	_hovered = false
	if _panel:
		_panel.position.x = _origin_x
		_panel.position.y = _origin_y
	if fade:
		modulate = Color(0.5, 0.5, 0.5, 0.25)
