shader_type canvas_item;
// Découpe ronde des portraits, bord franc.
void fragment() {
	COLOR.a *= step(length(UV - 0.5), 0.5);
}
