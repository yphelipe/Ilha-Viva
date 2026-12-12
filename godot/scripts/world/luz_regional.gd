extends RefCounted
## Campo de luz ambiental independente da arte. Uma amostra por tile,
## suavizada separadamente nos dois eixos. Não escreve PNGs ou muda o layout.
const CAMINHO := "res://data/identidade_regioes.json"
const RAIO := 3
const NEUTRO := Vector3(0.0,1.0,1.0)
const MINIMO := Vector3(-0.025,0.70,0.84)
const MAXIMO := Vector3(0.025,1.0,1.04)

static func numero(v: Variant, lo: float, hi: float) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi

static func validar(d: Variant, ids: Array) -> String:
	if not d is Dictionary or d.get("schema")!=1 or not d.get("perfis") is Dictionary:
		return "perfil regional inválido"
	var p: Dictionary = d.perfis
	if p.size()!=ids.size():
		return "cobertura regional incompleta"
	for id in ids:
		if not p.has(id) or not p[id] is Dictionary:
			return "região sem perfil: "+String(id)
		var a: Dictionary = p[id]
		if not numero(a.get("h"),MINIMO.x-0.000001,MAXIMO.x+0.000001) or not numero(a.get("s"),MINIMO.y-0.000001,MAXIMO.y+0.000001) or not numero(a.get("v"),MINIMO.z-0.000001,MAXIMO.z+0.000001):
			return "luz fora da faixa: "+String(id)
		for k in ["materiais","marcos"]:
			if not a.get(k) is String or String(a[k]).strip_edges().is_empty():
				return "identidade regional incompleta: "+String(id)
		for k in ["base","acento"]:
			var cores: Variant = a.get(k)
			if not cores is Array or cores.is_empty() or cores.size()>5:
				return "referências cromáticas inválidas: "+String(id)
			for hex in cores:
				if not hex is String or not Color.html_is_valid(hex) or String(hex).length()!=7:
					return "cor inválida: "+String(id)
	return ""

static func codificar(v: Vector3) -> Color:
	var q: Vector3 = ((v-MINIMO)/(MAXIMO-MINIMO)).clamp(Vector3.ZERO,Vector3.ONE)
	return Color(q.x,q.y,q.z,1.0)

static func decodificar(c: Color) -> Vector3:
	return MINIMO+Vector3(c.r,c.g,c.b)*(MAXIMO-MINIMO)

static func ler() -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))

static func ids_de(l: Object) -> Array:
	var ids: Array = []
	for r in l.mundo.regioes.values():
		ids.append(String(r.id))
	return ids

static func campo(l: Object,d: Variant = null) -> Image:
	if d==null:
		d=ler()
	var w: int = l.w
	var h: int = l.h
	var out := Image.create(w,h,false,Image.FORMAT_RGBA8)
	var erro := validar(d,ids_de(l))
	if erro!="":
		push_error(erro)
		out.fill(codificar(NEUTRO))
		return out
	var p: Dictionary = d.perfis
	var bruto := PackedVector3Array()
	var horizontal := PackedVector3Array()
	bruto.resize(w*h)
	horizontal.resize(w*h)
	for y in range(h):
		for x in range(w):
			var r: Dictionary = p[String(l.regiao(Vector2i(x,y)).id)]
			bruto[y*w+x] = Vector3(float(r.h),float(r.s),float(r.v))
	# Kernel separável de sete tiles. Limita diferenças entre fronteiras,
	# sem criar células artificiais nem mexer nas bordas Wang.
	var divisor: float = float(2*RAIO+1)
	for y in range(h):
		for x in range(w):
			var soma := Vector3.ZERO
			for dx in range(-RAIO,RAIO+1):
				soma+=bruto[y*w+clampi(x+dx,0,w-1)]
			horizontal[y*w+x]=soma/divisor
	for y in range(h):
		for x in range(w):
			var soma := Vector3.ZERO
			for dy in range(-RAIO,RAIO+1):
				soma+=horizontal[clampi(y+dy,0,h-1)*w+x]
			out.set_pixel(x,y,codificar(soma/divisor))
	return out
