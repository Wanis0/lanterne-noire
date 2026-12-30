shader_type canvas_item;
// Pixels nets à toute échelle, teinte rouge à l'impact, gel, silhouette d'encre en course, puis dissolution en cendres.
uniform vec4 flash : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform vec4 edge : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float ink = 0.0;
uniform float dissolve = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

void fragment() {
	// texture filtrée : on ne mélange deux pixels voisins que sur un pixel d'écran
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 b = floor(p + 0.5);
	vec4 c = texture(TEXTURE, (b + clamp((p - b) / max(fwidth(p), vec2(0.0001)), -0.5, 0.5)) * TEXTURE_PIXEL_SIZE);
	vec2 px = floor(p);
	float n = hash(px) * 0.45 + hash(floor(px / 3.0)) * 0.55;
	float l = dot(c.rgb, vec3(0.35, 0.5, 0.15));
	c.rgb = mix(c.rgb, flash.rgb * (0.35 + 1.1 * l), amount);
	c.rgb = mix(c.rgb, vec3(0.035, 0.03, 0.05), ink);
	if (dissolve > 0.0) {
		if (n < dissolve) discard;
		if (n < dissolve + 0.14) c.rgb = edge.rgb;
	}
	COLOR = c * COLOR.a;
	COLOR.rgb = c.rgb;
}
