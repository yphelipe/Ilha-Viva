extends SceneTree
## Viagem contínua em terreno real. A partida já tem a vara. O acerto
## do duelo é simulado, mas a interação, a linha e o estoque são reais.
const F = preload("res://scripts/sim/farm_sim.gd")
const T = preload("res://scripts/sim/trajeto_toque.gd")
const DT := 0.05
var passos := 0

func _init() -> void:
	for nivel in [0,1,2]:
		if not viagem(nivel):
			push_error("ROTA_MM45J falhou, nível %d" % nivel)
			quit(1)
			return
	print("ROTA_MM45J_OK lotes=3 margens=2 viagens=3 quadros=",passos)
	quit()

func caminhar(s: Object, fim: Vector2i) -> bool:
	var t := T.new()
	s.tool_idx = F.Defs.TOOLS.find("mao")
	t.planejar(s,fim)
	for i in 300:
		if t.pontos.is_empty():
			break
		var antes: Vector2 = s.pos
		t.avancar(s,Vector2.ZERO,DT)
		s.avancar_minutos(DT*s.minutos_por_segundo())
		s.tick_mundo(DT)
		passos += 1
		if s.loc != "fazenda" or not s._pe_livre(s.pos) or s.pos.distance_to(antes)>70.0*DT+0.001:
			push_error("Movimento inválido de %s a %s" % [antes,s.pos])
			return false
	if not t.pontos.is_empty() or s.pos.distance_to(F._centro(fim))>=0.05:
		push_error("Rota interrompida em %s, destino %s" % [s.celula(),fim])
		return false
	return true

func margem(s: Object, agua: Vector2i, direcao: Vector2i, encher: bool) -> bool:
	if not caminhar(s,agua-2*direcao) or not caminhar(s,agua-direcao):
		return false
	if s.alvo()!=agua or s.lay.corpo_agua(agua).get("id","")!="lagoa_fazenda":
		push_error("Margem errada em %s" % s.celula())
		return false
	var proibido := T.new()
	proibido.planejar(s,agua)
	if not proibido.pontos.is_empty():
		return false
	if encher:
		s.tool_idx = F.Defs.TOOLS.find("regador")
		if s.water!=0 or s.contexto().tipo!="encher" or not s.usar().ok or s.water!=s.capacidade_agua():
			push_error("Regador em %s" % s.celula())
			return false
		s.tool_idx = F.Defs.TOOLS.find("mao")
	var ctx: Dictionary = s.contexto()
	if ctx.tipo!="pescar" or not ctx.ok or ctx.habitat!="lagoa":
		push_error("Pesca indisponível em %s, %s" % [s.celula(),ctx])
		return false
	var lancamentos: int = s.pescas_hoje
	if not s.usar().ok or s.pescas_hoje!=lancamentos+1:
		return false
	var peixe: String = s.peixe_da_linha()
	var antes: int = s.inv.get(peixe,0)
	var captura: Dictionary = s.pescar_resolver(true)
	return captura.ok and captura.peixe==peixe and s.inv.get(peixe,0)==antes+1

func viagem(nivel: int) -> bool:
	var s := F.new()
	s.day=68
	s.minute=675
	s.clima="sol"
	s.water=0
	s.prog.melhorias["roca"]=nivel
	if s.lay.aplicar_expansoes(nivel)!=nivel*10 or s.celula()!=s.lay.spawn:
		return false
	var loja: Vector2i = s.lay.portal_sala("mercearia").retorno
	var praca: Array = s.lay.mundo.destinos.praca
	var estrada := Vector2i(39,19)
	if not margem(s,Vector2i(27,15),Vector2i.RIGHT,true):
		return false
	for c: Vector2i in [estrada,loja,Vector2i(praca[0],praca[1]),estrada]:
		if not caminhar(s,c):
			return false
	if not margem(s,Vector2i(35,15),Vector2i.LEFT,false):
		return false
	if not caminhar(s,Vector2i(20,19)) or not caminhar(s,s.lay.spawn):
		return false
	print("ROTA_MM45J nivel=",nivel," volta=",s.celula()," pescas=",s.pescas_hoje," agua=",s.water)
	return s.pescas_hoje==2 and s.water==s.capacidade_agua() and not s.lay.porteira_aberta
