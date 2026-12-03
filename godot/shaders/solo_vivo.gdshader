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
	vec2 q = floor(wp / 2.0) * 2.0;                 // 2x2 blocos: todo ruído é pixelado, sem suavização incompatível com pixel art
	vec4 s = texture(soil_coarse, UV);
	float wear = texture(wear_map, UV).r;
	float n = vnoise(q / 7.0) * 0.55 + vnoise(q / 2.7) * 0.30 + vnoise(q / 1.3) * 0.15;
	float blue = step(0.05, base.b - base.r);
	float grassy = step(0.03, base.g - max(base.r, base.b)) * (1.0 - blue);
	float dirt = (1.0 - grassy) * (1.0 - blue);
	float snowy = step(0.82, (base.r + base.g + base.b) / 3.0);
	float k = effects * (1.0 - snowy);
	vec3 c = base.rgb;
	// umidade em 4 degraus com dither de ruído (sem gradiente liso): escurece em passos
	float wet_raw = clamp(s.r + rain_now * 0.25, 0.0, 1.0);
	float wq = floor(clamp(wet_raw + (n - 0.5) * 0.35, 0.0, 1.0) * 4.0 + 0.5) / 4.0;
	c *= mix(1.0, 0.80, wq * (1.0 - blue) * k);
	float dryq = floor(clamp((1.0 - wet_raw) + (n - 0.5) * 0.3, 0.0, 1.0) * 3.0 + 0.5) / 3.0;
	c = mix(c, c * vec3(1.10, 1.05, 0.90), dryq * (dirt * 0.55 + s.a * dirt * 0.35 + dry_season * 0.4) * k);
	// grão da terra/areia e seixos: valores discretos por bloco
	float grain = floor((n - 0.5) * 6.0 + 0.5) / 6.0;
	c *= 1.0 + grain * (0.10 + 0.08 * s.a) * dirt * k;
	float peb = step(0.965, hash(floor(wp / 2.0))) * dirt;
	c *= 1.0 - 0.22 * peb * k;
	// pisoteio: terra batida binária com borda de ruído
	float bare = step(0.52, wear + (n - 0.5) * 0.40) * grassy;
	c = mix(c, vec3(0.52, 0.42, 0.29) * (1.0 - 0.28 * wq), bare * k);
	c = mix(c, c * vec3(0.90, 1.0, 0.84), step(0.5, s.b + (n - 0.5) * 0.3) * grassy * 0.35 * k);
	// lama: manchas binárias onde úmido e gasto/caminho
	// M18: a lama vem do PISOTEIO (caminho gasto); solo escuro de remendo (húmus, várzea) não vira placa marrom só porque chove (peso do chão genérico 0,35 -> 0,12)
	float mud_score = wet_raw * (wear * 1.3 + dirt * 0.12) + (n - 0.5) * 0.25;
	float mud = step(0.42, mud_score) * (1.0 - blue);
	c = mix(c, vec3(0.31, 0.23, 0.16), mud * 0.7 * k);
	// poças: forma por ruído de baixa frequência pixelado; 3 tons chapados (aro úmido, água, brilho de céu), cobertura máxima ~45%
	float pond = clamp((s.g * 14.0 - 3.0) / 20.0, 0.0, 1.0);
	float np = vnoise(q / 19.0) * 0.7 + vnoise(q / 7.0) * 0.3;
	float thr = 0.82 - 0.27 * pond;
	float on = step(0.02, pond) * (1.0 - blue) * k;
	float fill = step(thr, np) * on;
	float rim = (step(thr - 0.03, np) - step(thr, np)) * on;
	float deep = step(thr + 0.07, np);
	vec3 water_c = mix(vec3(0.38, 0.52, 0.60), vec3(0.30, 0.43, 0.52), deep);
	c = mix(c, c * vec3(0.60, 0.56, 0.50), rim);
	c = mix(c, water_c, fill);
	float spark = step(0.94, hash(floor(wp / 2.0) + 7.0)) * fill * (1.0 - deep);
	c = mix(c, vec3(0.74, 0.84, 0.88), spark);
	c *= 1.0 - 0.06 * rain_now * k;
	COLOR = vec4(c, base.a);
}
