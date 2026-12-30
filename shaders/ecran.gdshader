shader_type canvas_item;
// Agrandit l'image du jeu : pixels nets même quand le facteur n'est pas entier.
void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 b = floor(p + 0.5);
	COLOR = vec4(texture(TEXTURE, (b + clamp((p - b) / max(fwidth(p), vec2(0.0001)), -0.5, 0.5)) * TEXTURE_PIXEL_SIZE).rgb, 1.0);
}
