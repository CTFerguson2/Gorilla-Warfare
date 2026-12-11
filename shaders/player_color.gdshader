shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

uniform vec4 tint : source_color = vec4(1.0, 0.0, 0.0, 0.35);

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = tint.a;
}