extends RefCounted
## Paleta sazonal PROVISORIA (tratamento do motor, nao arte): ajusta os tons do terreno e da vegetacao por ocre/ferrugem (outono) ou neve azulada
## (inverno) e da mais vico ao verao. Culturas, animais, construcoes e personagem nao sao tocados. Arte sazonal definitiva (PixelLab) segue pendente.
const CODIGO := """
shader_type canvas_item;
uniform sampler2D luz_local : filter_linear, repeat_disable;
uniform float reflexo = 0.0;
uniform vec2 dimensoes = vec2(0.0);
// Iluminação ambiental regional, não substitui os materiais PixelLab.
uniform sampler2D luz_regional : filter_linear, repeat_disable;
uniform vec2 dimensoes_regionais = vec2(0.0);
uniform float intensidade_regional = 0.0;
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
	if (folhagem == 2) {
		// Perenes conservam sua silhueta verde mesmo com geada.
		if (estacao == 2) {
			o = mix(t.rgb, hsv2rgb(vec3(hsv.x*0.88,hsv.y*0.81,hsv.z*0.92)),verde);
		} else if (estacao == 3) {
			o = mix(t.rgb,vec3(0.58,0.72,0.80)*hsv.z+0.18,verde*(0.38+0.55*hsv.z));
		}
	} else if (estacao == 0 || estacao == 1) {
		// correcao de paleta medida contra a referencia: grama H+0.05/S x1.15 ; folhagem H+0.018/S x1.24 (nossa arte e mais clara e dessaturada)
		float k = float(estacao);
		vec3 h2 = (folhagem == 0)
			? vec3(hsv.x + 0.05, min(hsv.y * 1.15 * (1.0 + 0.05 * k), 1.0), hsv.z * (0.90 + 0.04 * k))
			: vec3(hsv.x + 0.018, min(hsv.y * 1.24 * (1.0 + 0.03 * k), 1.0), hsv.z * (0.90 + 0.03 * k));
		o = mix(t.rgb, hsv2rgb(h2), verde);
	} else if (estacao == 2) {
		vec3 h2 = (folhagem == 0)
			? vec3(mix(0.052, 0.099, clamp((hsv.z - 0.4) * 2.0, 0.0, 1.0)), min(hsv.y * 0.91 + 0.08, 1.0), hsv.z * 0.96)
			: vec3(mix(0.011, 0.108, clamp((hsv.z - 0.25) * 1.8, 0.0, 1.0)), min(hsv.y * 1.18 + 0.08, 0.90), min(hsv.z * 1.05, 1.0));
		o = mix(t.rgb, hsv2rgb(h2), verde);
	} else if (estacao == 3) {
		vec3 neve = vec3(0.60, 0.70, 0.85) + hsv.z * vec3(0.30, 0.24, 0.14);
		o = mix(t.rgb, neve, verde * 0.97);
	}
	if (dimensoes.x > 0.0 && folhagem == 0) {
		vec4 mapa = texture(luz_local, pos_mundo / dimensoes);
		vec3 luz = mapa.rgb;
		float terra = (1.0-smoothstep(0.13,0.165,hsv.x))*smoothstep(0.08,0.28,hsv.y);
		if (estacao == 2) {
			o = mix(o,t.rgb*vec3(1.09,0.91,0.82),terra);
			o *= mix(vec3(1.0),vec3(0.91,0.79,0.83),verde*luz.b);
		} else if (estacao == 3) {
			o = mix(o,vec3(0.75,0.79,0.86)*hsv.z+0.10,terra*0.48);
		}
		// Contraste do barro por estação. Mantém as transições dos tiles originais.
		vec3 barro = t.rgb*vec3(0.96,0.88,0.94);
		if (estacao == 1) {
			barro *= vec3(0.96,0.95,0.92);
		} else if (estacao == 2) {
			barro *= vec3(1.04,0.96,0.93);
		} else if (estacao == 3) {
			barro = mix(barro,vec3(0.78,0.80,0.86)*hsv.z+0.08,0.55);
		}
		o = mix(o,barro,terra*0.72);
		// Água rasa turquesa, mar aberto mais escuro. Preserva o desenho das ondas.
		if (hsv.x > 0.49 && hsv.x < 0.70 && hsv.y > 0.27) {
			if (estacao == 3 && mapa.a >= 0.5) {
				// Cristas da arte original imóveis sob uma camada leitosa.
				float borda = 1.0-smoothstep(0.05,0.24,luz.r);
				o = mix(vec3(0.65,0.68,0.76),vec3(0.94,0.95,0.99),
					clamp(0.07+0.44*borda+0.40*smoothstep(0.28,0.82,luz.b)+0.19*smoothstep(0.52,0.77,t.g)-0.22*luz.g,0.0,1.0));
			} else {
				// A lagoa tem apenas três células até o centro. A cor anterior
				// usava a profundidade de mar aberto para todos os corpos.
				// R mede a distância da margem em sextos de célula do campo.
				// B varia com o relevo local e quebra as faixas concêntricas.
				float nivel = luz.r + (luz.b - 0.5) * 0.14;
				float canal = smoothstep(0.16,0.28,nivel);
				float poco = smoothstep(0.345,0.395,nivel);
				float mar = smoothstep(0.52,0.98,nivel);
				vec3 tom = mix(vec3(1.03,1.055,0.895),vec3(0.91,0.929,0.895),canal);
				tom = mix(tom,vec3(0.79,0.768,0.746),poco);
				tom = mix(tom,vec3(0.70,0.674,0.727),mar);
				// Na lagoa da fazenda, o banco de areia perde luz conforme a
				// distância real da margem. Deixar os brilhos do tile intactos.
				if (pos_mundo.x>=416.0 && pos_mundo.x<608.0 && pos_mundo.y>=160.0 && pos_mundo.y<288.0) {
					float fundo = smoothstep(0.12,0.52,nivel);
					float leito = 1.0 - smoothstep(0.62,0.74,t.g);
					vec3 areia = vec3(1.31,1.055,0.92);
					vec3 sombra = vec3(0.77,0.83,0.96);
					tom *= mix(vec3(1.0),mix(areia,sombra,fundo),leito);
				}
				// O traço escuro da barranca e as cristas vêm do tile original.
				// A copa próxima escurece a margem. O fundo não pulsa.
				float barranca = 1.0 - smoothstep(0.48,0.56,t.g);
				float crista = smoothstep(0.59,0.65,t.g) * smoothstep(0.035,0.17,luz.r);
				vec2 pixel = floor(pos_mundo);
				float fase = dot(pixel,vec2(0.09,0.19)) + 3.0*luz.b + floor(TIME*6.0)*0.43;
				o *= tom * (1.0 - 0.11*barranca - 0.16*luz.g + reflexo*crista*sin(fase));
			}
		} else {
			// Na mata o solo é úmido. Nos altos a relva seca primeiro.
			barro *= mix(vec3(1.05,1.03,1.01),vec3(0.78,0.79,0.80),luz.b);
			o = mix(o,barro,terra*0.42);
			o *= mix(vec3(1.0),vec3(0.68,0.78,0.90),luz.g);
			if (estacao == 3) {
				o *= mix(vec3(1.04,1.03,1.0),vec3(0.86,0.91,0.97),verde*luz.b);
			}
			if (estacao < 2) {
				o *= mix(vec3(1.0),vec3(0.74,0.94,1.12),verde*luz.b);
			}
		}
	}
	// Só os verdes do cenário exterior. Água, pedra, telhas, objetos e pele
	// não recebem esta modulação. No inverno mantém o tratamento original.
	if (intensidade_regional > 0.0 && dimensoes_regionais.x > 0.0 && estacao >= 0 && estacao < 3 && verde > 0.0) {
		vec3 campo = texture(luz_regional, pos_mundo / dimensoes_regionais).rgb;
		vec3 ajuste = mix(vec3(-0.025,0.70,0.84),vec3(0.025,1.0,1.04),campo);
		float peso = intensidade_regional * verde * (folhagem == 0 ? 1.0 : 0.60);
		if (estacao == 2) {
			peso *= 0.30;
			ajuste.x = 0.0; // preservar leitura ocre/alaranjada do outono.
		}
		vec3 ambiente = rgb2hsv(clamp(o,0.0,1.0));
		ambiente.x = fract(ambiente.x + ajuste.x * peso);
		ambiente.y = clamp(ambiente.y * mix(1.0,ajuste.y,peso),0.0,1.0);
		ambiente.z = clamp(ambiente.z * mix(1.0,ajuste.z,peso),0.0,1.0);
		o = hsv2rgb(ambiente);
	}
	COLOR = vec4(o, t.a);
}
"""
static var _shader: Shader
static var _mats: Array = [null, null, null]

## tipo 0 = terreno (grama), 1 = folhagem (arvores/arbustos). 2 = perenes. Compartilham o shader e a estacao.
static func material(tipo: int = 0) -> ShaderMaterial:
	if _mats[tipo] == null:
		# Mesmo programa nos três materiais. Manter os parâmetros por
		# instância sem pedir três compilações do mesmo fonte GLES.
		if _shader == null:
			_shader = Shader.new()
			_shader.code = CODIGO
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = _shader
		m.set_shader_parameter("folhagem", tipo)
		_mats[tipo] = m
	return _mats[tipo]

static func definir(est: int) -> void:
	for t in _mats.size():
		material(t).set_shader_parameter("estacao", est)
