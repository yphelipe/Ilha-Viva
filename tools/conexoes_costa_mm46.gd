extends SceneTree
## Usa a seta do guia e o mesmo planejador de passos do toque.
## Nas portas a caminhada termina do lado de fora, sem trocar de cenário.
const F = preload("res://scripts/sim/farm_sim.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const T = preload("res://scripts/sim/trajeto_toque.gd")
const DT := 0.10
var quadros := 0
var portas := 0
var desvios := 0

func caminho(s: Object, id: String) -> String:
	var alvo: Vector2i = s.lay.spawn
	var volta := id==""
	if volta:
		s.guia.marcar(s,alvo)
	else:
		s.guia.definir(s,id)
		var xy: Array = G.PARADAS[id] if id in G.PARADAS else s.lay.mundo.destinos[id]
		alvo = Vector2i(xy[0],xy[1])
	var servico := String(s.lay.gatilho(alvo).get("tipo",""))
	var porta := servico=="entrar_casa" or servico.begins_with("sala:")
	if porta:
		portas+=1
	if not s.guia.distancias.has(s.celula()):
		return "sem rota"
	var t := T.new()
	var parado := 0
	var indicacao := ""
	for i in 1800:
		if t.pontos.is_empty():
			if s.celula()==alvo:
				return ""
			indicacao=s.guia.indicar(s)
			if s.guia.desvio.size()>1:
				desvios+=1
			if indicacao.count(" · ")>=2:
				var d: Variant = G.RUMOS.find_key(indicacao.get_slice(" · ",1))
				if d==null:
					return "rumo ilegível"
				var prox: Vector2i=s.celula()+d
				if porta and prox==alvo and not volta:
					return ""
				t.planejar(s,prox)
		var antes:Vector2=s.pos
		t.avancar(s,Vector2.ZERO,DT)
		s.avancar_minutos(DT*s.minutos_por_segundo())
		s.tick_mundo(DT)
		quadros+=1
		if s.loc!="fazenda" or not s._pe_livre(s.pos) or s.pos.distance_to(antes)>70*DT+0.001:
			return "deslocamento inválido"
		parado=parado+1 if s.pos==antes else 0
		if parado>130:
			return "parado "+str(s.celula())+" alvo "+str(alvo)+" indica "+indicacao
	return "excedeu percurso em "+str(s.celula())

func _init():
	var falhas := 0
	var total := 0
	var clima := OS.get_environment("CLIMA_QA")
	if clima=="":
		clima="sol"
	var avatar := OS.get_environment("ROTA_AVATAR")
	if avatar=="":
		avatar="feminino"
	var modelo := F.new()
	var ids: Array=modelo.lay.mundo.destinos.keys()+G.PARADAS.keys()
	assert(ids.size()>=26 and "nascente" in ids and "viveiro" in ids)
	for id in ids:
		var s=F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
		s.avatar=avatar
		s.tool_idx=F.Defs.TOOLS.find("mao")
		s.day=86 if clima=="neve" else 6
		s.minute=420
		s.clima=clima
		s.clima_forcado=clima
		var erro:=caminho(s,id)
		var etapa:="ida"
		if erro=="":
			etapa="volta"
			erro=caminho(s,"")
		if erro!="":
			print("FALHA ",id," ",etapa," ",erro)
			falhas+=1
		else:
			total+=1
	print("CONEXOES ",avatar," ",clima," destinos=",ids.size()," ida_volta=",total," desvios=",desvios," portas=",portas," quadros=",quadros," falhas=",falhas)
	quit(int(falhas>0))
