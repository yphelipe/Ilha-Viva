extends RefCounted
## Aparencia da protagonista (criacao de personagem): cor da roupa por recolor SELETIVO de matiz (so o azul da camisa/macacao muda; pele,
## cabelo e detalhes ficam). PROVISORIO e honesto: nao e arte nova; variacoes de cabelo/rosto/corpo exigem arte PixelLab (ver PLANO_LOTE_B_PIXELLAB.md).
const PALETAS := [
	{"nome": "Azul", "shift": 0.0, "sat": 1.0, "val": 1.0, "cor": Color(0.25, 0.45, 0.8)},
	{"nome": "Vermelho", "shift": 0.43, "sat": 1.0, "val": 1.0, "cor": Color(0.8, 0.22, 0.2)},
	{"nome": "Verde", "shift": -0.24, "sat": 0.95, "val": 0.95, "cor": Color(0.3, 0.65, 0.3)},
	{"nome": "Roxo", "shift": 0.21, "sat": 0.9, "val": 1.0, "cor": Color(0.55, 0.3, 0.75)},
	{"nome": "Amarelo", "shift": 0.56, "sat": 1.0, "val": 1.1, "cor": Color(0.9, 0.75, 0.2)},
	{"nome": "Rosa", "shift": 0.35, "sat": 0.75, "val": 1.15, "cor": Color(0.9, 0.5, 0.65)},
]
const SHADER := """
shader_type canvas_item;
uniform float shift = 0.0;
uniform float sat_mult = 1.0;
uniform float val_mult = 1.0;
uniform vec3 reforco = vec3(1.0);   // MM15-A: luz propria do interior continuo (cancela o tom do exterior)
vec3 rgb2hsv(vec3 c){ vec4 K=vec4(0.,-1./3.,2./3.,-1.); vec4 p=mix(vec4(c.bg,K.wz),vec4(c.gb,K.xy),step(c.b,c.g)); vec4 q=mix(vec4(p.xyw,c.r),vec4(c.r,p.yzx),step(p.x,c.r)); float d=q.x-min(q.w,q.y); float e=1e-10; return vec3(abs(q.z+(q.w-q.y)/(6.*d+e)), d/(q.x+e), q.x); }
vec3 hsv2rgb(vec3 c){ vec4 K=vec4(1.,2./3.,1./3.,3.); vec3 p=abs(fract(c.xxx+K.xyz)*6.-K.www); return c.z*mix(K.xxx,clamp(p-K.xxx,0.,1.),c.y); }
void fragment(){
	vec4 t = COLOR;
	vec3 h = rgb2hsv(t.rgb);
	if (h.x > 0.48 && h.x < 0.68 && h.y > 0.3) {
		h.x = fract(h.x + shift);
		h.y = clamp(h.y * sat_mult, 0., 1.);
		h.z = clamp(h.z * val_mult, 0., 1.);
		COLOR = vec4(hsv2rgb(h), t.a);
	}
	COLOR.rgb *= reforco;
}
"""
static var _sh: Shader

## Sempre devolve material (shift neutro para a roupa original): usado so no interior continuo, onde o reforco de luz e necessario.
static func material_luz(i: int) -> ShaderMaterial:
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _sh
	var ok: bool = i > 0 and i < PALETAS.size()
	m.set_shader_parameter("shift", float(PALETAS[i].shift) if ok else 0.0)
	m.set_shader_parameter("sat_mult", float(PALETAS[i].sat) if ok else 1.0)
	m.set_shader_parameter("val_mult", float(PALETAS[i].val) if ok else 1.0)
	return m

static func total() -> int:
	return PALETAS.size()

static func valida(i: Variant) -> bool:
	return (i is int or i is float) and float(i) == floorf(float(i)) and int(i) >= 0 and int(i) < PALETAS.size()

## null para a cor original (sem shader: custo zero).
static func material(i: int) -> ShaderMaterial:
	if i <= 0 or i >= PALETAS.size():
		return null
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _sh
	m.set_shader_parameter("shift", float(PALETAS[i].shift))
	m.set_shader_parameter("sat_mult", float(PALETAS[i].sat))
	m.set_shader_parameter("val_mult", float(PALETAS[i].val))
	return m
