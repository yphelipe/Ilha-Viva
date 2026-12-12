extends RefCounted
## Paleta sazonal PROVISORIA (tratamento do motor, nao arte): so troca os VERDES do terreno e da vegetacao por ocre/ferrugem (outono) ou neve azulada
## (inverno) e da mais vico ao verao. Culturas, animais, construcoes e personagem nao sao tocados. Arte sazonal definitiva (PixelLab) segue pendente.
const CODIGO := """
shader_type canvas_item;
uniform sampler2D luz_local : filter_linear, repeat_disable;
uniform float reflexo = 0.0;
uniform vec2 dimensoes = vec2(0.0);
varying vec2 pos_mundo;
void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX,0.0,1.0)).xy;
}
uniform int estacao = 0;     // -1 = neutro (identidade, usado no teste)
uniform int folhagem = 0;    // 0 terreno/grama, 1 copas de arvores e arbustos
vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}
vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}
void fragment() {
	vec4 t = COLOR;        // no Godot 4 o COLOR ja chega multiplicado pela textura e pelo modulate
	vec3 hsv = rgb2hsv(t.rgb);
	float verde = smoothstep(0.16, 0.22, hsv.x) * (1.0 - smoothstep(0.46, 0.52, hsv.x)) * smoothstep(0.10, 0.22, hsv.y);
	vec3 o = t.rgb;
	if (estacao == 0 || estacao == 1) {
		// correcao de paleta medida contra a referencia: grama H+0.05/S x1.15 ; folhagem H+0.018/S x1.24 (nossa arte e mais clara e dessaturada)
		float k = float(estacao);
		vec3 h2 = (folhagem == 0)
			? vec3(hsv.x + 0.05, min(hsv.y * 1.15 * (1.0 + 0.05 * k), 1.0), hsv.z * (0.90 + 0.04 * k))
			: vec3(hsv.x + 0.018, min(hsv.y * 1.24 * (1.0 + 0.03 * k), 1.0), hsv.z * (0.90 + 0.03 * k));
		o = mix(t.rgb, hsv2rgb(h2), verde);
	} else if (estacao == 2) {
		vec3 h2 = (folhagem == 0)
			? vec3(mix(0.12, 0.17, clamp((hsv.z - 0.4) * 2.0, 0.0, 1.0)), min(hsv.y * 1.1 + 0.05, 1.0), hsv.z * 0.98)
			: vec3(mix(0.02, 0.09, clamp((hsv.z - 0.25) * 1.8, 0.0, 1.0)), min(hsv.y * 1.8 + 0.1, 1.0), min(hsv.z * 1.05, 1.0));
		o = mix(t.rgb, hsv2rgb(h2), verde);
	} else if (estacao == 3) {
		vec3 neve = vec3(0.60, 0.70, 0.85) + hsv.z * vec3(0.30, 0.24, 0.14);
		o = mix(t.rgb, neve, verde * 0.92);
	}
	if (dimensoes.x > 0.0 && folhagem == 0) {
		vec3 luz = texture(luz_local, pos_mundo / dimensoes).rgb;
		// Água rasa turquesa, mar aberto mais escuro. Preserva o desenho das ondas.
		if (hsv.x > 0.49 && hsv.x < 0.70 && hsv.y > 0.27) {
			// Modula a luz apenas nas cristas desenhadas no tile, sem deslocar a margem.
			float brilho = smoothstep(0.56,0.73,t.g) * smoothstep(0.02,0.16,luz.r);
			o *= 1.0 + reflexo * brilho * sin(pos_mundo.x*0.05+pos_mundo.y*0.08+floor(TIME*6.0)*0.45);
			o *= mix(vec3(0.68,1.07,0.87),vec3(0.44,0.62,0.81),smoothstep(0.05,1.0,luz.r));
		} else {
			o *= mix(vec3(1.0),vec3(0.68,0.78,0.90),luz.g);
			if (estacao < 2) {
				o *= mix(vec3(1.0),vec3(0.74,0.94,1.12),verde*luz.b);
			}
		}
	}
	COLOR = vec4(o, t.a);
}
"""
static var _mats: Array = [null, null]

## tipo 0 = terreno (grama), 1 = folhagem (arvores/arbustos). Os dois compartilham o shader e a estacao.
static func material(tipo: int = 0) -> ShaderMaterial:
	if _mats[tipo] == null:
		var sh: Shader = Shader.new()
		sh.code = CODIGO
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("folhagem", tipo)
		_mats[tipo] = m
	return _mats[tipo]

static func definir(est: int) -> void:
	for t in range(2):
		material(t).set_shader_parameter("estacao", est)
