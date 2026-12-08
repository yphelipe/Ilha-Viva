extends RefCounted
## PROVISORIO (pendencia de arte): moradores usam o rig da protagonista recolorido por shader ate existir arte PixelLab propria
## (aprovacao de orcamento pendente). Nao conta como arte definitiva em nenhuma avaliacao.
const SHADER := """
shader_type canvas_item;
uniform float hue_shift = 0.0;
uniform float sat_mult = 1.0;
uniform float val_mult = 1.0;
vec3 rgb2hsv(vec3 c){ vec4 K=vec4(0.,-1./3.,2./3.,-1.); vec4 p=mix(vec4(c.bg,K.wz),vec4(c.gb,K.xy),step(c.b,c.g)); vec4 q=mix(vec4(p.xyw,c.r),vec4(c.r,p.yzx),step(p.x,c.r)); float d=q.x-min(q.w,q.y); float e=1e-10; return vec3(abs(q.z+(q.w-q.y)/(6.*d+e)), d/(q.x+e), q.x); }
vec3 hsv2rgb(vec3 c){ vec4 K=vec4(1.,2./3.,1./3.,3.); vec3 p=abs(fract(c.xxx+K.xyz)*6.-K.www); return c.z*mix(K.xxx,clamp(p-K.xxx,0.,1.),c.y); }
void fragment(){
	vec4 t = COLOR;
	vec3 h = rgb2hsv(t.rgb);
	h.x = fract(h.x + hue_shift);
	h.y = clamp(h.y * sat_mult, 0., 1.);
	h.z = clamp(h.z * val_mult, 0., 1.);
	COLOR = vec4(hsv2rgb(h), t.a);
}
"""
static var _sh: Shader

static func material(hue: float, sat: float = 1.0, val: float = 1.0) -> ShaderMaterial:
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _sh
	m.set_shader_parameter("hue_shift", hue)
	m.set_shader_parameter("sat_mult", sat)
	m.set_shader_parameter("val_mult", val)
	return m
