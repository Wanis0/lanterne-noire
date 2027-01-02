// Couleurs d'un monde : les verts deviennent « feuille », puis la clarté est relue sur trois couleurs (ombre, milieu, lumière).
uniform vec3 feuille = vec3(1.0);
uniform float feuillage = 0.0;
uniform float sature = 1.0;
uniform vec3 noir = vec3(0.0);
uniform vec3 milieu = vec3(0.5);
uniform vec3 clair = vec3(1.0);
uniform float mele = 0.0;

vec3 monde(vec3 c) {
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	float v = clamp((c.g - max(c.r * 0.92, c.b)) * 7.0, 0.0, 1.0) * feuillage;
	c = mix(c, feuille * l, v);
	c = mix(vec3(l), c, sature);
	vec3 g = l < 0.5 ? mix(noir, milieu, l * 2.0) : mix(milieu, clair, l * 2.0 - 1.0);
	return mix(c, g, mele);
}
