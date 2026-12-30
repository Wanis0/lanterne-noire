shader_type canvas_item;
// Éclair blanc à l'impact, gel, puis dissolution en cendres.
uniform vec4 flash : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform vec4 edge : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float dissolve = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

void fragment() {
	vec4 c = COLOR;
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	float n = hash(px) * 0.45 + hash(floor(px / 3.0)) * 0.55;
	c.rgb = mix(c.rgb, flash.rgb, amount);
	if (dissolve > 0.0) {
		if (n < dissolve) discard;
		if (n < dissolve + 0.14) c.rgb = edge.rgb;
	}
	COLOR = c;
}
