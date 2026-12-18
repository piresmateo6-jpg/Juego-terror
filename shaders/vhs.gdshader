// Filtro VHS: líneas de barrido, corrimiento de color, ruido y viñeta.
// Se aplica sobre la imagen 3D ya pixelada (estilo PS1).
shader_type canvas_item;

uniform float intensidad : hint_range(0.0, 1.0) = 0.6;
uniform float corrimiento_color : hint_range(0.0, 0.01) = 0.002;
uniform float lineas : hint_range(50.0, 800.0) = 320.0;
uniform float ruido : hint_range(0.0, 0.3) = 0.06;
uniform float vineta : hint_range(0.0, 2.0) = 0.9;
// Se sube desde el script en los sustos para que la imagen "se rompa".
uniform float interferencia : hint_range(0.0, 1.0) = 0.0;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;

	// Temblor horizontal de la cinta (más fuerte con interferencia).
	float banda = step(0.985 - interferencia * 0.3, azar(vec2(floor(uv.y * 40.0), floor(TIME * 12.0))));
	uv.x += (banda * 0.02 + sin(uv.y * 300.0 + TIME * 5.0) * 0.0006) * (intensidad + interferencia * 3.0);

	// Corrimiento de color (rojo y azul desplazados).
	float c = corrimiento_color * (1.0 + interferencia * 6.0);
	vec3 col;
	col.r = texture(TEXTURE, uv + vec2(c, 0.0)).r;
	col.g = texture(TEXTURE, uv).g;
	col.b = texture(TEXTURE, uv - vec2(c, 0.0)).b;

	// Líneas de barrido.
	float scan = 0.5 + 0.5 * sin(uv.y * lineas * 3.14159);
	col *= mix(1.0, 0.82 + 0.18 * scan, intensidad);

	// Ruido de cinta.
	float n = azar(uv * vec2(431.0, 197.0) + fract(TIME) * 100.0);
	col += (n - 0.5) * (ruido + interferencia * 0.4);

	// Viñeta.
	vec2 d = uv - 0.5;
	col *= clamp(1.0 - dot(d, d) * vineta * 1.6, 0.0, 1.0);

	COLOR = vec4(col, 1.0);
}
