shader_type canvas_item;
// Teinte rouge à l'impact, gel, silhouette d'encre en course, puis dissolution en cendres.
uniform vec4 flash : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform vec4 edge : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float ink = 0.0;
uniform float dissolve = 0.0;
uniform vec4 rim : source_color = vec4(0.0);   // liseré clair du héros

varying float voile;

void vertex() { voile = COLOR.a; }

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	vec2 px = floor(p);
	float n = hash(px) * 0.45 + hash(floor(px / 3.0)) * 0.55;
	float l = dot(c.rgb, vec3(0.35, 0.5, 0.15));
	c.rgb = mix(c.rgb, flash.rgb * (0.35 + 1.1 * l), amount);
	c.rgb = mix(c.rgb, vec3(0.035, 0.03, 0.05), ink);
	if (dissolve > 0.0) {
		if (n < dissolve) discard;
		if (n < dissolve + 0.14) c.rgb = edge.rgb;
	}
	if (rim.a > 0.0 && c.a < 0.1 && dissolve <= 0.0) {
		vec2 u = TEXTURE_PIXEL_SIZE;
		float a = max(max(texture(TEXTURE, UV + vec2(u.x, 0.0)).a, texture(TEXTURE, UV - vec2(u.x, 0.0)).a), max(texture(TEXTURE, UV + vec2(0.0, u.y)).a, texture(TEXTURE, UV - vec2(0.0, u.y)).a));
		c = vec4(rim.rgb, rim.a * step(0.5, a));
	}
	COLOR = c * voile;
	COLOR.rgb = c.rgb;
}
