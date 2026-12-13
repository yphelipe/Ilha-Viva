extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const M = preload("res://scripts/sim/memorias_lugar.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
var checks := 0
var falhas := 0
func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		push_error(msg)
		falhas += 1

## Localiza uma posição adjacente válida; não representa uma caminhada completa.
func apontar(s: Object, id: String) -> bool:
	s.loc = "fazenda"
	s.tool_idx = D.TOOLS.find("mao")
	for o in s.lay.objects:
		if o.id != id:
			continue
		for g in o.get("gatilhos",[]):
			if g.tipo != "ler":
				continue
			var c := Vector2i(int(o.x)+int(g.dx),int(o.y)+int(g.dy))
			for lado in D.DIRS:
				s.pos = F._centro(c-Vector2i(D.DIRS[lado]))
				s.facing = String(lado)
				if s._pe_livre(s.pos) and s.contexto().get("tipo","")=="ler" and s.lay.gatilho(c).get("obj","")==id:
					return true
	return false

func _init() -> void:
	var s = F.new()
	s.day = 5
	check(M.total(s.prog.stats)==0 and M.ler(s.prog.stats,"vbarco").is_empty(),"novo save sem memórias inventadas")
	check(not M.registrar(s,Vector2i(-1,-1)),"sem registro remoto")
	for id in M.NOTAS:
		check(Guia.NOMES.has(M.NOTAS[id].destino),"destino de pista conhecido")
		var ok := apontar(s,String(id))
		check(ok,"gatilho ativo com acesso físico: "+String(id))
		if not ok:
			continue
		var antes: Dictionary = s.para_dict().duplicate(true)
		check(s.contexto().get("detalhe_hud","")=="Anotar memória do lugar","dica no HUD")
		check(s.para_dict()==antes,"consultar contexto não registra")
		var energia: int = s.energy
		var ouro: int = s.gold
		var inv: Dictionary = s.inv.duplicate(true)
		check(s.usar().ok,"observar de fato")
		check(M.ler(s.prog.stats,String(id)).get("dia",0)==5,"memória guardada")
		check(s.energy==energia and s.gold==ouro and s.inv==inv,"sem recompensa ou custo artificial")
		s.day = 6
		check(s.usar().ok and M.ler(s.prog.stats,String(id)).get("dia",0)==5,"reler mantém a primeira data")
		s.day = 5
	check(M.NOTAS.size()==15 and M.total(s.prog.stats)==15,"doze memórias únicas")
	s.day=6
	var save: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var novo = F.new()
	check(novo.de_dict(save).is_empty() and M.total(novo.prog.stats)==M.NOTAS.size(),"recarga real")
	var mm55: Dictionary = save.duplicate(true)
	for id in ["pc_placa_ponta","pc_placa_mirante","pc_placa_bosque"]:
		mm55.progresso.stats.erase(M.PREFIXO+id)
	var legado55 = F.new()
	check(legado55.de_dict(mm55).is_empty() and M.total(legado55.prog.stats)==12,"save MM55 conserva doze memórias")
	var antigo: Dictionary = save.duplicate(true)
	for id in ["mb_placa_221","mb_placa_222","vs_cais","vs_rede","pc_placa_ponta","pc_placa_mirante","pc_placa_bosque"]:
		antigo.progresso.stats.erase(M.PREFIXO+id)
	var legado = F.new()
	check(legado.de_dict(antigo).is_empty() and M.total(legado.prog.stats)==8,"save MM54 preserva oito descobertas sem inventar as novas")
	var ruim: Dictionary = save.duplicate(true)
	ruim.progresso.stats["memoria_lugar_vbarco"]=7
	check(not F.new().de_dict(ruim).is_empty(),"rejeita data futura")
	ruim=save.duplicate(true)
	ruim.progresso.stats["memoria_lugar_inexistente"]=1
	check(not F.new().de_dict(ruim).is_empty(),"rejeita objeto desconhecido")
	ruim=save.duplicate(true)
	ruim.progresso.stats["ler"]=0
	check(not F.new().de_dict(ruim).is_empty(),"registro exige evidência de leitura")
	check(M.validar({"ler":10},6),"save antigo continua válido")
	print("MEMORIAS_LUGAR checks=",checks," falhas=",falhas)
	if falhas==0:
		print("MEMORIAS_LUGAR_OK")
	quit(int(falhas>0))
