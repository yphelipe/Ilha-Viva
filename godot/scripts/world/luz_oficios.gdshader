shader_type canvas_item;
// Luz incidente na superfície PixelLab do cômodo. Não cria contorno,
// cobertura, cor sólida, textura de efeito nem pixels fora da sala.
uniform bool maquina = false;
uniform bool camadas = false;
varying vec2 posicao_sala;

void vertex() {
	// A luz de uma janela atravessa fundo, piso recortado e móveis
	// no mesmo eixo. O UV de cada Sprite2D recomeçaria junto à peça.
	posicao_sala = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

uniform vec2 corpo = vec2(-100.0);
uniform vec4 abertura_a;
uniform vec4 abertura_b;
uniform vec4 abertura_c;
uniform vec2 posto;
uniform float sol;
uniform float calor;
uniform float candeia = 0.0;

float abertura(vec2 p, vec4 janela) {
	vec2 d = p - janela.xy;
	// Peitoril e piso recebem luz pelo mesmo eixo. A luz oblíqua
	// alcança mais longe no vão largo e perde força junto aos umbrais.
	float fundo = max(0.0, d.y);
	float largura = janela.z + fundo * 0.135;
	float feixe = abs(d.x - fundo * 0.32) / largura;
	return (1.0 - smoothstep(0.67, 1.32, feixe))
		* smoothstep(-20.0, -5.0, d.y)
		* (1.0 - smoothstep(12.0, janela.w, d.y));
}

void fragment() {
	vec2 p = floor(camadas ? posicao_sala : UV / TEXTURE_PIXEL_SIZE);
	if (maquina) {
		// Transparência de oclusão só na interseção com o corpo. O pé
		// e as laterais da moega continuam opacos durante a travessia.
		float d = length((p - corpo) / vec2(12.0, 19.0));
		float pes = smoothstep(6.0, 13.0, p.y - corpo.y);
		COLOR.a *= mix(0.14, 1.0, max(pes, smoothstep(0.66, 1.28, d)));
		COLOR.rgb *= mix(vec3(0.90,0.86,0.88),vec3(1.0),sol);
	} else {
		float luz = max(abertura(p, abertura_a), max(abertura(p, abertura_b), abertura(p, abertura_c)));
		// Degraus de luz em pixels nativos, mantendo veios, juntas e sombras.
		luz = floor(luz * 12.0 + 0.5) / 12.0;
		float perto = 1.0 - smoothstep(4.0, 94.0, length((p - posto) * vec2(0.92, 1.22)));
		vec3 sombra = mix(vec3(0.59,0.65,0.83), vec3(0.90,0.91,0.99), sol);
		vec3 ambiente = sombra + vec3(0.23,0.20,0.11)*luz*sol;
		ambiente += vec3(0.53,0.36,0.13)*perto*(calor + (1.0-sol)*0.82);
		if (candeia > 0.0) {
			float d = length((p - vec2(216.0,60.0))*vec2(1.0,1.14));
			float luz_local = 1.0 - smoothstep(3.0,49.0,d);
			ambiente += vec3(0.83,0.37,0.052)*luz_local*luz_local*candeia;
		}
		COLOR.rgb *= ambiente;
	}
}
