shader_type canvas_item;
// Le sol et l'horizon aux couleurs du monde.
#include "res://shaders/teinte.gdshaderinc"

varying vec4 ton;

void vertex() { ton = COLOR; }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(monde(c.rgb), c.a) * ton;
}
