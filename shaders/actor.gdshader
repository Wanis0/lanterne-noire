shader_type canvas_item;
// Teinte rouge à l'impact, gel, silhouette d'encre en course, puis dissolution en cendres.
uniform vec4 flash : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform vec4 edge : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float ink = 0.0;
uniform float dissolve = 0.0;
// élite : liseré d'un pixel et corps teinté
uniform vec4 aura : source_color = vec4(1.0);
uniform float elite = 0.0;
// mondes : pris dans une coque de glace, relevé en ombre d'encre
uniform float givre = 0.0;
uniform float ombre = 0.0;
// gardien rare : clarté relue sur trois couleurs
uniform float rare = 0.0;
uniform vec3 r_noir = vec3(0.0);
uniform vec3 r_milieu = vec3(0.5);
uniform vec3 r_clair = vec3(1.0);

varying float voile;

void vertex() { voile = COLOR.a; }

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	vec2 px = floor(p);
	float n = hash(px) * 0.45 + hash(floor(px / 3.0)) * 0.55;
	float l = dot(c.rgb, vec3(0.35, 0.5, 0.15));
	if (rare > 0.0) {
		float k = clamp(l * 1.35, 0.0, 1.0);
		c.rgb = mix(c.rgb, k < 0.5 ? mix(r_noir, r_milieu, k * 2.0) : mix(r_milieu, r_clair, k * 2.0 - 1.0), rare);
	}
	c.rgb = mix(c.rgb, flash.rgb * (0.35 + 1.1 * l), amount);
	c.rgb = mix(c.rgb, vec3(0.035, 0.03, 0.05), ink);
	if (givre > 0.0) {
		float clair = l * 1.2 + 0.30 * step(0.86, fract((px.x + px.y) * 0.045));
		c.rgb = mix(c.rgb, mix(vec3(0.20, 0.42, 0.75), vec3(0.93, 0.99, 1.0), clamp(clair, 0.0, 1.0)), 0.75);
	}
	if (ombre > 0.0) {
		c.rgb = mix(vec3(0.05, 0.04, 0.09), vec3(0.46, 0.40, 0.60), l * l * 1.3);
		c.a *= 0.88;
	}
	if (elite > 0.0) {
		float beat = 0.75 + 0.25 * sin(TIME * 7.0);
		c.rgb = mix(c.rgb, aura.rgb * (0.25 + 1.1 * l), 0.38 * elite);
		if (c.a < 0.5 && dissolve <= 0.0) {
			vec2 e = TEXTURE_PIXEL_SIZE;
			float m = max(max(texture(TEXTURE, UV + vec2(e.x, 0.0)).a, texture(TEXTURE, UV - vec2(e.x, 0.0)).a), max(texture(TEXTURE, UV + vec2(0.0, e.y)).a, texture(TEXTURE, UV - vec2(0.0, e.y)).a));
			if (m > 0.5) c = vec4(aura.rgb * beat, 1.0);
		}
	}
	if (dissolve > 0.0) {
		if (n < dissolve) discard;
		if (n < dissolve + 0.14) c.rgb = edge.rgb;
	}
	COLOR = c * voile;
	COLOR.rgb = c.rgb;
}
