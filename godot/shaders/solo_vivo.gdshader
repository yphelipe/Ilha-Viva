shader_type canvas_item;
// M12 solo vivo: lê os estados da simulação (umidade, poça, matéria orgânica, areia, pisoteio) e altera a aparência do chão ASSADO (arte PixelLab).
// Determinístico: ruído por pixel de mundo, sem tempo, sem cintilação. Efeitos de estado, não substituem os ativos finais.
uniform sampler2D soil_coarse : filter_linear, repeat_disable;   // 8x7: R umidade, G poça, B orgânico, A areia
uniform sampler2D wear_map : filter_linear, repeat_disable;      // 96x49: R pisoteio
uniform float effects = 1.0;      // 0..1 (reduzido no inverno e no modo "reduzir efeitos")
uniform float dry_season = 0.0;   // 0..1 seca visual pela estação
uniform float rain_now = 0.0;     // 0..1 chuva caindo agora (escurece e brilha as poças)

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 wp = UV / TEXTURE_PIXEL_SIZE;
	vec4 s = texture(soil_coarse, UV);
	float wear = texture(wear_map, UV).r;
	float n = vnoise(wp / 7.0) * 0.55 + vnoise(wp / 2.7) * 0.30 + vnoise(wp / 1.3) * 0.15;
	float blue = smoothstep(0.02, 0.10, base.b - base.r);
	float grassy = smoothstep(0.0, 0.07, base.g - max(base.r, base.b)) * (1.0 - blue);
	float dirt = (1.0 - grassy) * (1.0 - blue);
	float snowy = smoothstep(0.78, 0.92, (base.r + base.g + base.b) / 3.0);
	float k = effects * (1.0 - snowy);
	vec3 c = base.rgb;
	float wet = clamp(s.r + rain_now * 0.25, 0.0, 1.0);
	// umidade escurece e satura; seca clareia a terra e a areia
	c *= mix(1.0, 0.80, wet * (1.0 - blue) * k);
	c = mix(c, c * vec3(1.10, 1.05, 0.90), (1.0 - wet) * (dirt * 0.55 + s.a * dirt * 0.35 + dry_season * 0.4) * k);
	// grão da terra e areia (escala consistente, estável)
	c *= 1.0 + (n - 0.5) * (0.10 + 0.08 * s.a) * dirt * k;
	// seixos esparsos nos caminhos
	float peb = step(0.965, hash(floor(wp / 2.0))) * dirt;
	c *= 1.0 - 0.22 * peb * k;
	// pisoteio: terra batida aparece na grama gasta; vegetação orgânica escurece e esverdeia
	float bare = smoothstep(0.30, 0.75, wear + (n - 0.5) * 0.30) * grassy;
	c = mix(c, vec3(0.52, 0.42, 0.29) * (1.0 - 0.28 * wet), bare * 0.9 * k);
	c = mix(c, c * vec3(0.90, 1.0, 0.84), s.b * grassy * 0.35 * k);
	// lama: úmido + gasto (ou caminho de terra)
	float mud = wet * smoothstep(0.25, 0.7, wear * 1.3 + dirt * 0.35) * (1.0 - blue);
	c = mix(c, vec3(0.31, 0.23, 0.16), mud * 0.6 * k);
	// poças: manchas por ruído onde há água na superfície
	float pond = clamp((s.g * 14.0 - 3.0) / 20.0, 0.0, 1.0);   // s.g = mm/14 -> mm; poças só acima de 3 mm, cobertura máxima ~45%
	float np = vnoise(wp / 13.0) * 0.65 + vnoise(wp / 5.0) * 0.35;   // poças em manchas maiores, ligadas ao relevo suave
	float thr = 0.80 - 0.30 * pond;
	float pm = smoothstep(thr, thr + 0.035, np) * step(0.02, pond) * (1.0 - blue) * k;
	float rim = (smoothstep(thr - 0.035, thr, np) - smoothstep(thr, thr + 0.035, np)) * step(0.02, pond) * (1.0 - blue) * k;
	vec3 water_c = mix(vec3(0.36, 0.49, 0.56), vec3(0.58, 0.69, 0.75), clamp((np - thr) * 3.0, 0.0, 1.0));
	c = mix(c, c * vec3(0.62, 0.58, 0.52), rim * 0.7);          // borda úmida e escura da poça
	c = mix(c, water_c, pm * 0.82);
	// chuva escurece o conjunto
	c *= 1.0 - 0.06 * rain_now * k;
	COLOR = vec4(c, base.a);
}
