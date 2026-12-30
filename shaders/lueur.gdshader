shader_type canvas_item;
render_mode blend_add;
// Lueur en paliers tramés : jamais de dégradé lisse, quelle que soit sa taille.
float bayer(vec2 p) {
	ivec2 i = ivec2(p) % 4;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[i.y * 4 + i.x]) + 0.5) / 16.0;
}
void fragment() {
	float a = texture(TEXTURE, UV).a * COLOR.a * 5.0;
	COLOR.a = floor(a + bayer(FRAGCOORD.xy)) / 5.0 * 0.8;
}
