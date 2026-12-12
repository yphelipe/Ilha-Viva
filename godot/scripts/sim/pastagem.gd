extends RefCounted
## Pastagem finita. O capim consumido é o mesmo recurso da foice.
const D = preload("res://scripts/sim/defs.gd")
const G = preload("res://scripts/sim/gado.gd")
const C = preload("res://scripts/sim/circuitos.gd")
const Rotina = preload("res://scripts/sim/rotina_animais.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const CHAVE := "pastagem_ativa"
const PREFIXO := "pastagem_"
const DIRS := [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]

static func liberada(s: Object) -> bool:
	return not s.carreira.is_empty() and C.total(s,0)==C.ROTAS[0].size()

static func ativa(s: Object) -> bool:
	return liberada(s) and s.prog.stats.get(CHAVE,0)==1

static func alternar(s: Object) -> bool:
	if not liberada(s):
		return false
	if ativa(s):
		s.prog.stats.erase(CHAVE)
		limpar_rotas(s)
	else:
		s.prog.stats[CHAVE]=1
	return true

static func validar(st: Dictionary, carreira: bool) -> bool:
	if not st.has(CHAVE):
		return true
	if not carreira or not Solo.inteiro(st[CHAVE],1,1):
		return false
	for id in C.ROTAS[0]:
		if not st.has(C.CHAVE+id):
			return false
	return true

static func celula(pe: Vector2) -> Vector2i:
	return Vector2i(floori(pe.x/D.TILE),floori(pe.y/D.TILE))

## Busca local em células livres da área física de circulação.
static func candidatas(s: Object, area: Dictionary, pe: Vector2, prefixo: String, raio: float) -> Array[String]:
	var ids: Array[String]=[]
	if not is_finite(pe.x) or not is_finite(pe.y):
		return ids
	var ini:=celula(pe)
	if not area.has(ini) or s.lay.bloqueada(ini):
		return ids
	var fila: Array[Vector2i]=[ini]
	var vistos: Dictionary={ini:0}
	var i: int=0
	while i<fila.size():
		var c: Vector2i=fila[i]
		i+=1
		var centro:=Vector2(c*D.TILE)+Vector2(8,8)
		var id: String=s.lay.recurso_ferramenta_em(c)
		if id.begins_with(prefixo) and pe.distance_to(centro)<=raio and s.recurso_disponivel(id) and not id in ids:
			ids.append(id)
		if int(vistos[c])>=3:
			continue
		for off in DIRS:
			var v: Vector2i=c+Vector2i(off)
			if vistos.has(v) or not area.has(v) or s.lay.terreno(v)!="g" or s.lay.bloqueada(v):
				continue
			vistos[v]=int(vistos[c])+1
			fila.append(v)
	return ids

## Revalida a refeição inteira antes de consumir. Não cria estoque.
static func consumir(s: Object, ids: Array[String], n: int) -> bool:
	if n<=0 or ids.size()<n:
		return false
	var vistos: Dictionary={}
	for i in range(n):
		var id: String=ids[i]
		if not id.begins_with(PREFIXO) or vistos.has(id) or not s.recurso_disponivel(id):
			return false
		var r: Dictionary=s.lay.recurso_de(id)
		if r.get("item","")!="racao" or int(r.get("qtd",0))!=1 or r.get("ferramenta","")!="foice":
			return false
		vistos[id]=true
	for id in vistos:
		s.recursos_colhidos[id]=s.day
	return true

static func alimentar_ave(s: Object) -> bool:
	if s.galinhas<=0 or s.alimentadas>=s.galinhas or s.bando==null:
		return false
	if Rotina.aves(s.minute,s.clima,s.estacao())!="pasto":
		return false
	# A rotação preexistente determina a próxima adulta elegível.
	var id: int=posmod(s.alimentadas+s.day-1,s.galinhas)
	for b in s.bando.birds:
		if int(b.id)!=id or b.get("fase","")!="pasto" or b.get("estado","")!="parada":
			continue
		var ids: Array[String]=candidatas(s,s.bando.allowed,Vector2(b.pos),"pastagem_aves_",18.0)
		if not consumir(s,ids,D.RACAO_POR_GALINHA):
			return false
		s.alimentadas+=1
		s._ev("alimentar")
		s.prog.somar("pasto_porcoes",D.RACAO_POR_GALINHA)
		s.log.append("aviso:Uma galinha encontrou capim no terreiro.")
		return true
	return false

static func alimentar_zebus(s: Object) -> int:
	if s.rebanho==null or Rotina.zebus(s.minute,s.clima,s.estacao())!="pasto":
		return 0
	var n: int=0
	for z in s.gado:
		if G.alimentada(z,s.day):
			continue
		for a in s.rebanho.donos:
			if not bool(a.get("ativo",false)) or int(a.slot)!=int(z.id) or a.get("fase","")!="pasto" or a.get("estado","")!="pastar":
				continue
			var ids: Array[String]=candidatas(s,s.rebanho.cells,Vector2(a.pos),"pastagem_zebu_",36.0)
			if consumir(s,ids,G.RACAO_POR_ZEBU):
				G.alimentar(z,s.day)
				s._ev("alimentou_zebu")
				s.prog.somar("pasto_porcoes",G.RACAO_POR_ZEBU)
				s.log.append("aviso:"+G.nome(int(z.id))+" comeu na campina.")
				n+=1
			break
	return n

static func tick(s: Object) -> Dictionary:
	var r: Dictionary={"aves":0,"zebus":0}
	if not ativa(s) or s.estacao()==3 or s.clima in ["chuva","neve"]:
		return r
	r.aves=int(alimentar_ave(s))
	r.zebus=alimentar_zebus(s)
	return r

## Nenhuma rota fica ativa durante descanso, chuva, inverno ou suspensão.
static func limpar_rotas(s: Object) -> void:
	if s.bando!=null and not s.bando.forragem.is_empty():
		s.bando.definir_forragem({})
	if s.rebanho!=null and not s.rebanho.forragem.is_empty():
		s.rebanho.definir_forragem({})

## Calcula destinos possíveis sem consumir. Para o zebu, só oferece centros
## com pegada livre e duas touceiras alcançáveis no mesmo local.
static func orientar(s: Object) -> void:
	if not ativa(s) or s.estacao()==3 or s.clima in ["chuva","neve"]:
		limpar_rotas(s)
		return
	var aves: Dictionary={}
	if s.bando!=null and s.galinhas>0 and s.alimentadas<s.galinhas and Rotina.aves(s.minute,s.clima,s.estacao())=="pasto":
		var alvos: Array[Vector2i]=[]
		for c in s.bando.cells:
			var id: String=s.lay.recurso_ferramenta_em(c)
			if id.begins_with("pastagem_aves_") and s.recurso_disponivel(id):
				alvos.append(c)
		if not alvos.is_empty():
			aves[posmod(s.alimentadas+s.day-1,s.galinhas)]=alvos
	if s.bando!=null:
		s.bando.definir_forragem(aves)
	var zebus: Dictionary={}
	if s.rebanho!=null and Rotina.zebus(s.minute,s.clima,s.estacao())=="pasto":
		var famintos: Array[int]=[]
		for z in s.gado:
			if not G.alimentada(z,s.day):
				famintos.append(int(z.id))
		if not famintos.is_empty():
			var alvos: Array[Vector2i]=[]
			for c in s.rebanho.cells:
				var p: Vector2=Vector2(Vector2i(c)*D.TILE)+Vector2(8,8)
				if s.rebanho.pe_livre(p) and candidatas(s,s.rebanho.cells,p,"pastagem_zebu_",36.0).size()>=G.RACAO_POR_ZEBU:
					alvos.append(Vector2i(c))
			if not alvos.is_empty():
				for id in famintos:
					zebus[id]=alvos
	if s.rebanho!=null:
		s.rebanho.definir_forragem(zebus)

static func ficha(s: Object) -> Dictionary:
	var r: Dictionary={"liberada":liberada(s),"ativa":ativa(s),"aves":0,"zebu":0,"total_aves":0,"total_zebu":0,"pendentes":C.racoes(s),"consumidas":int(s.prog.stats.get("pasto_porcoes",0))}
	for o in s.lay.objects:
		var id: String=String(o.id)
		if not id.begins_with(PREFIXO):
			continue
		var grupo: String="aves" if id.begins_with("pastagem_aves_") else "zebu"
		r["total_"+grupo]+=1
		if s.recurso_disponivel(id):
			r[grupo]+=1
	return r
