extends SceneTree
## Godot --headless --path godot -s "$PWD/tools/rotina_mares_mm47.gd"
## Só o jogador é posicionado para a conversa. Os moradores saem e voltam a pé.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=F.Mares
const V=F.Viveiro
const PONTOS:={"teo":Vector2i(70,62),"lucia":Vector2i(64,63)}
const PASSO:=0.25

func _init():
	call_deferred("rodar")

func preparar(fase:String, destino:String, clima:String) -> RefCounted:
	var s:=F.new()
	s.day=4
	s.minute=360
	s.clima=clima
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var escolha:=1 if destino=="casa" else 2
	var d:=4 if fase=="espera" else 3
	var st:Dictionary=s.prog.stats
	st[V.ABERTURA]=1
	if escolha==2:
		st[V.PRIMEIRA]=d
		st[V.ULTIMA]=d
		st[V.TOTAL]=1
	if fase=="fim":
		st[M.MEMORIA]=escolha
		st[M.PRIMEIRO]=4
		st[M.ULTIMO]=4
		st[M.TOTAL]=1
	else:
		st[M.ABERTURA]=1
		st[M.PESCA]=2
		st[M.CALDO]=d
		st[M.ESCOLHA]=escolha
		st[M.DECISAO]=d
	assert(M.validar(st,s.day))
	assert(M.estado(s)==fase and M.escolha(s)==destino)
	return s

func conversa(s:Object,id:String,destino:String):
	var origem:Vector2=s.pos
	s.pos=F._centro(PONTOS[id]+Vector2i.DOWN)
	s.facing="cima"
	assert(s._pe_livre(s.pos) and s.contexto().get("morador")==id)
	var antes:Dictionary=s.inv.duplicate()
	var pontos:int=s.vizinhos.amizades[id].pontos
	var r:Dictionary=s.conversar_com(id)
	if not r.get("mares",false):
		r=s.conversar_com(id)
	assert(r.get("mares",false),str(r))
	var esperada:String={"teo":["sementes","tigela"],"lucia":["saquinhos","muda"]}[id][int(destino=="feira")]
	assert(r.texto.contains(esperada),r.texto)
	assert(s.conversar_com(id).pontos==0 and s.vizinhos.amizades[id].pontos==pontos+20 and s.inv==antes)
	s.pos=origem

func percurso(fase:String,destino:String,clima:String):
	var s:=preparar(fase,destino,clima)
	var v:Object=s.vizinhos
	var inicio:={}
	var chegou:={}
	var voltou:={}
	var antes:={}
	while s.minute<1558:
		s.tick_mundo(PASSO)
		for id in PONTOS:
			var porta:Vector2=v._centro(v._porta(id))
			var pos:Vector2=v.estado[id].pos
			if not v.presente(id):
				if inicio.has(id):
					assert(chegou.has(id) and pos.distance_to(porta)<0.01)
					voltou[id]=true
				continue
			assert(not voltou.has(id))
			if not inicio.has(id):
				antes[id]=porta
				inicio[id]=s.minute
			assert(v._livre_exterior(pos,s._celulas_do_pe()))
			var velocidade:float=v.VEL if id=="teo" else v.PASSO_LUCIA_MARES
			assert(pos.distance_to(antes[id])<=velocidade*PASSO+0.001)
			antes[id]=pos
			if id=="lucia":
				assert(s.minute>=1200 and not s.lay.sala_aberta("mercearia",s.minute))
			if not chegou.has(id) and pos.distance_to(v._centro(PONTOS[id]))<0.01:
				chegou[id]=s.minute
				conversa(s,id,destino)
		s.avancar_minutos(PASSO*s.minutos_por_segundo())
	print("MARES_VISITA ",fase," ",destino," ",clima," chegada=",chegou," volta=",voltou)
	assert(chegou.size()==2 and voltou.size()==2)

func rodar():
	for fase in ["espera","premio","fim"]:
		percurso(fase,"feira","sol")
		percurso(fase,"casa","chuva")
	var s:=preparar("premio","casa","sol")
	s.vizinhos.morar(true)
	s.minute=720
	s.tick_mundo(PASSO)
	assert(s.vizinhos.estado.teo.tipo_rotina=="util")
	s.vizinhos.morar(false)
	s.day=13
	s.tick_mundo(PASSO)
	assert(s.vizinhos.estado.teo.tipo_rotina=="feira")
	s.day=9
	s.tick_mundo(PASSO)
	assert(s.vizinhos.estado.teo.tipo_rotina=="especial:teo_rancho")
	print("ROTINA_MARES_MM47_OK")
	quit()
