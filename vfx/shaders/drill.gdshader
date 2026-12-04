shader_type canvas_item;

uniform float scroll_offset : hint_range(-1, 1) = 0.0;
//uniform float scroll_speed : hint_range(-10.0, 10.0) = 2.0;
uniform float axis_angle : hint_range(-3.14159, 3.14159) = 0.0;
uniform float cone_sharpness : hint_range(0.0, 1.0) = 1.0;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	
	if (original.a < 0.01) {
		COLOR = vec4(0.0);
	} else {
		vec2 uv = UV - 0.5;
		float c = cos(axis_angle), s = sin(axis_angle);
		vec2 r = vec2(uv.x * c - uv.y * s, uv.x * s + uv.y * c) + 0.5;
		
		float radius = max(0.5 * mix(1.0, 1.0 - r.y, cone_sharpness), 0.001);
		float band = radius * 2.0;
		//float new_u = (r.x - (0.5 - radius)) + TIME * scroll_speed * band;
		float new_u = (r.x - (0.5 - radius)) + scroll_offset * band;
		COLOR = vec4(texture(TEXTURE, vec2(mod(new_u, band) + (0.5 - radius), r.y)).rgb, original.a) * modulate;
	}
}