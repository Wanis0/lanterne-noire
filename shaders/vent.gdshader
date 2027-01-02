shader_type canvas_item;
// Le vent penche les feuillages, rangée par rangée et au pixel près ; le pied ne bouge pas.
uniform float force = 2.0;
uniform float phase = 0.0;

varying vec4 teinte;

void vertex() { teinte = COLOR; }

void fragment() {
	float y = 1.0 - UV.y;
	float d = sin(TIME * 1.1 + phase + y * 2.2) + 0.45 * sin(TIME * 2.7 + phase * 1.7 + y * 5.0);
	COLOR = texture(TEXTURE, UV + vec2(floor(d * force * y * y + 0.5) * TEXTURE_PIXEL_SIZE.x, 0.0)) * teinte;
}
