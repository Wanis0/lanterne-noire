shader_type canvas_item;
// Le vent penche les feuillages, rangée par rangée et au pixel près ; le pied ne bouge pas. force 0 : rien ne bouge.
// Porte aussi les couleurs du monde, et la neige sur tout ce qui a le ciel au-dessus (coiffe, en pixels).
#include "res://shaders/teinte.gdshaderinc"
uniform float force = 2.0;
uniform float phase = 0.0;
uniform float coiffe = 0.0;

varying vec4 ton;

void vertex() { ton = COLOR; }

void fragment() {
	float y = 1.0 - UV.y;
	float d = sin(TIME * 1.1 + phase + y * 2.2) + 0.45 * sin(TIME * 2.7 + phase * 1.7 + y * 5.0);
	vec2 p = UV + vec2(floor(d * force * y * y + 0.5) * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec4 c = texture(TEXTURE, p);
	c.rgb = monde(c.rgb);
	if (coiffe > 0.0 && c.a > 0.5) {
		vec2 h = p - vec2(0.0, coiffe * TEXTURE_PIXEL_SIZE.y);
		if (h.y < 0.0 || texture(TEXTURE, h).a < 0.5) {
			c.rgb = vec3(0.95, 0.98, 1.0);
		}
	}
	COLOR = c * ton;
}
