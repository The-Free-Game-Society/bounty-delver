shader_type canvas_item;

uniform vec2 sun_position = vec2(400.0, 100.0);
uniform vec2 object_position;
uniform bool mirrored = false;

void vertex() {

    vec2 v = VERTEX;

    if (mirrored) {
        v.x = -v.x;
    }

    vec2 shadow_dir = normalize(object_position - sun_position);

    float xSkewRatio = step(UV.y, .5);

    float shadow_length = length(object_position - sun_position) * 0.002;

    vec2 skewTransition = shadow_dir * shadow_length * abs(v.y) * xSkewRatio;

    vec2 skewScale = vec2(
        v.x,
        -(v.y + abs(v.y)) / 2.0
    );

    VERTEX = skewScale + skewTransition;
}

void fragment() {
    COLOR = vec4(vec3(0.0), 0.5 * COLOR.a);
}
