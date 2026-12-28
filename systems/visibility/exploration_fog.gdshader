shader_type spatial;

render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;


// ============================================================
// CONFIGURATION
// ============================================================

// Exploration visibility data with interpolated cell boundaries.
uniform sampler2D visibility_texture : filter_linear, repeat_disable;

// Colour applied to concealed terrain.
uniform vec3 fog_color : source_color = vec3(0.015, 0.015, 0.02);

// Darkness applied to previously explored terrain.
uniform float explored_darkness : hint_range(0.0, 1.0) = 0.65;

// Darkness applied to undiscovered terrain.
uniform float unexplored_darkness : hint_range(0.0, 1.0) = 1.0;

// Controls the softness of transitions between visibility states.
uniform float edge_softness : hint_range(0.0, 0.25) = 0.15;


// ============================================================
// FOG RENDERING
// ============================================================

// Converts interpolated visibility data into fog opacity,
// preserving the three exploration states.
void fragment() {
	float state = texture(visibility_texture, UV).r;

	float softness = max(edge_softness, 0.0001);

	float explored_transition = smoothstep(
		0.25 - softness,
		0.25 + softness,
		state
	);

	float visible_transition = smoothstep(
		0.75 - softness,
		0.75 + softness,
		state
	);

	float darkness = mix(
		unexplored_darkness,
		explored_darkness,
		explored_transition
	);

	darkness = mix(
		darkness,
		0.0,
		visible_transition
	);

	ALBEDO = fog_color;
	ALPHA = darkness;
}
