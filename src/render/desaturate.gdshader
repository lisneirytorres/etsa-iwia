// globalCompositeOperation "saturation" con gris #808080 y globalAlpha = amount (sceneryFx,
// L1554): deja el tono y la luminancia de lo ya pintado y quita saturación.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = texture(screen_tex, SCREEN_UV);
	float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(mix(c.rgb, vec3(l), amount), 1.0);
}
