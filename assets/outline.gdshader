// Author: Member 3 (game designer / UI/UX)
// Draws a colored outline around a sprite using its alpha mask.
shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform float outline_width : hint_range(0.0, 12.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (outline_width <= 0.0 || tex.a > 0.5) {
		COLOR = tex * COLOR;
	} else {
		vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
		float a = 0.0;
		for (int i = 0; i < 16; i++) {
			float angle = float(i) * 0.39269908; // 2*PI / 16
			vec2 dir = vec2(cos(angle), sin(angle));
			a = max(a, texture(TEXTURE, UV + dir * px).a);
			a = max(a, texture(TEXTURE, UV + dir * px * 0.5).a);
		}
		COLOR = a > 0.5 ? outline_color : vec4(0.0);
	}
}
