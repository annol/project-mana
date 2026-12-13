shader_type spatial;

render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform sampler2D visibility_texture : filter_nearest, repeat_disable;

uniform vec3 fog_color : source_color = vec3(0.015, 0.015, 0.02);

uniform float explored_darkness : hint_range(0.0, 1.0) = 0.65;
uniform float unexplored_darkness : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float state = texture(visibility_texture, UV).r;
	float darkness = unexplored_darkness;

	if (state > 0.75) {
		darkness = 0.0;
	} else if (state > 0.25) {
		darkness = explored_darkness;
	}

	ALBEDO = fog_color;
	ALPHA = darkness;
}