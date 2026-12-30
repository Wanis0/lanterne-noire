shader_type canvas_item;
// Dégradé doré des titres ; le contour sombre reste intact.
uniform float h = 20.0;
varying float y;
void vertex() { y = VERTEX.y / h; }
void fragment() {
	if (COLOR.r > 0.5) COLOR.rgb = mix(vec3(1.0, 0.96, 0.68), vec3(0.95, 0.60, 0.22), smoothstep(0.25, 0.85, y));
}
