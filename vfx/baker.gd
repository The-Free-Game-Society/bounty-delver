@tool
extends Sprite2D

@export_tool_button("Export", "ActionCut") var export_png = _bake_texture

@export var output_path: String = "res://baked_textures/"
@export var file_name: String = "baked_texture.png"

func _bake_texture():
	if texture == null:
		push_error("Sprite2D has no texture to bake.")
		return
	var image: Image
	
	if texture is Texture2D:
		image = texture.get_image()
	else:
		push_error("Unsupported texture type.")
		return
	
	if image == null:
		push_error("Failed to get image from texture.")
		return
	
	if not image.detect_alpha():
		image.convert(Image.FORMAT_RGBA8)
	
	if not DirAccess.dir_exists_absolute(output_path):
		DirAccess.make_dir_recursive_absolute(output_path)
	
	var full_path: String = output_path.path_join(file_name)
	
	var err: Error = image.save_png(full_path)
	if err != OK:
		push_error("Failed to save PNG: %s" % full_path)
	else:
		print("Texture baked successfully:", full_path)
