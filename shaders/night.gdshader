shader_type canvas_item;
// Bords légèrement assombris, et voile coloré pendant les techniques.
uniform vec2 center = vec2(0.5);
uniform vec2 extent = vec2(390.0, 600.0);
uniform float force = 1.0;
uniform vec4 wash : source_color = vec4(0.0);

void fragment() {
	float d = length((UV - center) * extent * vec2(1.0, 0.7));
	float dark = smoothstep(170.0, 420.0, d) * mix(0.14, 0.40, force);
	vec3 col = mix(vec3(0.05, 0.03, 0.07), wash.rgb * 0.45, clamp(wash.a * 1.5, 0.0, 1.0));
	COLOR = vec4(col, clamp(mix(dark, 0.42 + 0.35 * smoothstep(40.0, 380.0, d), wash.a), 0.0, 1.0));
}
