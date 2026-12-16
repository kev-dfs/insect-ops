shader_type sky;
// Cielo del jardín: azul arriba, tibio en el horizonte, un sol suave con su halo y nubes
// esponjosas que avanzan despacio. Para la luz (el reflejo del cielo) se usan sin nubes.
uniform vec3 arriba : source_color = vec3(0.20, 0.42, 0.80);
uniform vec3 medio : source_color = vec3(0.42, 0.63, 0.90);
uniform vec3 horizonte : source_color = vec3(0.86, 0.84, 0.80);
uniform vec3 suelo : source_color = vec3(0.42, 0.46, 0.40);
uniform vec3 color_sol : source_color = vec3(1.0, 0.86, 0.62);
uniform vec3 nube_luz : source_color = vec3(1.0, 0.97, 0.92);
uniform vec3 nube_sombra : source_color = vec3(0.72, 0.74, 0.82);
uniform float cubierto = 0.6;   // cuánto cielo tapan las nubes (0 a 1)
uniform float viento = 0.006;

// Con enteros: el seno da vetas y trozos con bordes rectos en algunas tarjetas de video.
float azar(vec2 p) {
	uvec2 q = uvec2(ivec2(p)) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	return float(n) * (1.0 / 4294967295.0);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), u.x),
		mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), u.x), u.y);
}

float capas(vec2 p) {
	float v = 0.0;
	float a = 0.55;
	for (int k = 0; k < 5; k++) {
		v += ruido(p) * a;
		p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.03 + vec2(1.7, 9.2);   // girada: sin vetas en cuadrícula
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	vec3 col = mix(horizonte, medio, smoothstep(0.0, 0.09, h));
	col = mix(col, arriba, smoothstep(0.08, 0.6, h));
	col = mix(col, suelo, smoothstep(0.0, -0.25, h));
	float hacia_sol = max(dot(d, LIGHT0_DIRECTION), 0.0);
	// El horizonte se entibia del lado del sol.
	col += color_sol * pow(hacia_sol, 6.0) * 0.18 * (1.0 - smoothstep(0.0, 0.5, h));
	if (!AT_CUBEMAP_PASS && h > 0.0) {
		// Las nubes, sobre un techo plano: más chicas y apretadas hacia el horizonte.
		vec2 uv = d.xz / (h + 0.08) * 0.9 + vec2(TIME * viento, TIME * viento * 0.4);
		float n = capas(uv);
		float corte = mix(0.72, 0.42, cubierto);
		float nube = smoothstep(corte, corte + 0.16, n) * smoothstep(0.0, 0.06, h);
		float panza = smoothstep(corte + 0.05, corte + 0.45, capas(uv + vec2(0.06, 0.03)));
		vec3 c = mix(nube_luz, nube_sombra, panza * 0.7);
		c += color_sol * pow(hacia_sol, 4.0) * 0.25;
		col = mix(col, c, nube * 0.92);
	}
	// El sol: un disco suave y un halo.
	col += color_sol * (smoothstep(0.9993, 0.9997, hacia_sol) * 2.5 + pow(hacia_sol, 220.0) * 0.6 + pow(hacia_sol, 18.0) * 0.12);
	COLOR = col;
}
