shader_type canvas_item;

uniform float threshold : hint_range(0.0, 1.0) = 0.5;
uniform float softness : hint_range(0.001, 1.0) = 0.3;
uniform bool invert = false;
uniform float alpha_boost : hint_range(0.5, 3.0) = 1.0;
uniform bool use_source_alpha = true;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float key = invert ? lum : (1.0 - lum);
	float soft = max(0.001, softness * 0.5);
	float alpha = smoothstep(threshold - soft, threshold + soft, key);
	alpha = pow(alpha, 1.0 / alpha_boost);
	if (use_source_alpha) {
		alpha *= tex.a;
	}
	COLOR = vec4(modulate.rgb, clamp(alpha, 0.0, 1.0) * modulate.a);
}