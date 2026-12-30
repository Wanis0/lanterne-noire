shader_type canvas_item;
// Nuit autour de la lanterne, et voile coloré pendant les sorts.
uniform vec2 center = vec2(0.5);
uniform vec2 extent = vec2(390.0, 600.0);
uniform vec4 wash : source_color = vec4(0.0);

void fragment() {
	float d = length((UV - center) * extent);
	float dark = smoothstep(80.0, 340.0, d) * 0.62;
	vec3 col = mix(vec3(0.03, 0.02, 0.09), wash.rgb, clamp(wash.a * 1.3, 0.0, 1.0));
	COLOR = vec4(col, clamp(mix(dark, 0.25 + 0.5 * smoothstep(20.0, 320.0, d), wash.a), 0.0, 1.0));
}
