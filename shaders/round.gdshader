shader_type canvas_item;
// Découpe ronde des portraits.
void fragment() {
	float d = length(UV - 0.5);
	COLOR.a *= 1.0 - smoothstep(0.5 - fwidth(d) * 1.5, 0.5, d);
}
