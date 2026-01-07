shader_type spatial;

uniform vec3 albedo : source_color = vec3(1.0);
uniform sampler2D texture_albedo : source_color;
uniform float speed = 1.0;
uniform float strength = 0.1;

void vertex() {
	// Cria um movimento de onda usando o tempo
	// VERTEX.y garante que a ponta balance mais que a raiz (se a raiz estiver no topo)
	float sway = sin(TIME * speed + VERTEX.x + VERTEX.z) * strength;
	
	// Multiplicamos por (1.0 - UV.y) para que o topo do cabelo (UV próximo de 0) 
	// fique parado e as pontas (UV próximo de 1) balancem.
	// Nota: Isso depende de como o seu UV foi feito no Blender.
	VERTEX.x += sway * UV.y;
	VERTEX.z += sway * UV.y;
}

void fragment() {
	vec4 albedo_tex = texture(texture_albedo, UV);
	ALBEDO = albedo.rgb * albedo_tex.rgb;
	ALPHA = albedo_tex.a; // Para transparência se o cabelo tiver
}
