@tool
class_name AdvancedBaker
extends SubViewport

@export_tool_button("Export", "Callable") var export_png: Callable = _bake
@export var output_path: String = "res://baked_textures/"
@export var file_name: String = "baked_canvas.png"


func _ready() -> void:
	transparent_bg = true
	render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	render_target_update_mode = SubViewport.UPDATE_ONCE


func _bake() -> void:
	var canvas_root: Control = _find_canvas_item()
	if canvas_root == null:
		push_error("No CanvasItem found to bake.")
		return

	canvas_root.queue_redraw()
	await RenderingServer.frame_post_draw

	var rect: Rect2 = canvas_root.get_rect()
	if rect.size == Vector2.ZERO:
		push_error("CanvasItem rect is empty.")
		return

	size = rect.size.ceil()
	#canvas_root.position = rect.position/2

	render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw

	var texture: ViewportTexture = get_texture()
	if texture == null:
		push_error("Failed to get ViewportTexture.")
		return

	var image: Image = texture.get_image()
	if image == null:
		push_error("Failed to get Image from ViewportTexture.")
		return

	image.convert(Image.FORMAT_RGBA8)

	if not DirAccess.dir_exists_absolute(output_path):
		DirAccess.make_dir_recursive_absolute(output_path)

	var full_path: String = output_path.path_join(file_name)
	var err: Error = image.save_png(full_path)

	if err != OK:
		push_error("Failed to save PNG: %s" % full_path)
	else:
		print("Canvas baked successfully:", full_path)


func _find_canvas_item() -> Control:
	for child: Node in get_children():
		if child is Control:
			return child as Control
	return null
