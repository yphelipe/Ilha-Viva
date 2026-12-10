extends SceneTree
## Execução diagnóstica longa e parametrizável; resultados não são
## garantia de equilíbrio humano. Sem mudar preços ou injetar recursos.
## --dias=336 --dificuldade=classico --estrategia=mista --acerto=0.7 --politica=ambos
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Emp = preload("res://scripts/tests/bot_empreendedor.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")

func _init() -> void:
	call_deferred("rodar")

func arg(chave: String, padrao: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+chave+"="):
			return a.substr(chave.length()+3)
	return padrao

func rodar() -> void:
	var dif: String = arg("dificuldade","classico")
	var politica: String = arg("politica","ambos")
	var estrategia: String = arg("estrategia","mista")
	var dias: int = int(arg("dias","336"))
	var acerto: float = float(arg("acerto","0.7"))
	if not politica in ["base","beneficio","estufa","ambos"] or not estrategia in ["agricultor","mista","pescador"] or dias<1 or dias>336 or not is_finite(acerto) or acerto<0.0 or acerto>1.0:
		push_error("Argumentos invalidos")
		quit(2)
		return
	var cfg: Dictionary = Perfis.criar("vida_livre",dif,true)
	if cfg.is_empty():
		push_error("Dificuldade invalida")
		quit(2)
		return
	var s = FarmSim.nova_carreira_configurada(cfg)
	var b = Emp.new(s,estrategia!="agricultor",estrategia!="pescador",24 if estrategia!="pescador" else 0)
	b.diversificado=true
	b.acerto=acerto
	if politica in ["beneficio","ambos"]:
		b.alvos.append("reforma_cabana")
	if politica in ["estufa","ambos"]:
		b.alvos.append("estufa")
	var min_ouro: int = s.gold
	var gasto_minutos: float = 0.0
	for i in range(dias):
		b.dia()
		min_ouro=mini(min_ouro,s.gold)
		gasto_minutos+=b.gasto
		if s.loc!="fazenda" or int(b.indicadores.falhas_rotas)>0 or s.gold<0:
			push_error("Falha de rota/estado no dia "+str(s.day))
			quit(1)
			return
		if i+1 in [7,28,112,224,336] or i+1==dias:
			var erro: String = FarmSim.validar(s.para_dict())
			if erro!="":
				push_error(erro)
				quit(1)
				return
			print("ECONOMIA_OBRAS_SIM "+JSON.stringify({"dificuldade":dif,"estrategia":estrategia,"politica":politica,"acerto":acerto,"dias":i+1,"ouro":s.gold,"min_ouro":min_ouro,"tempo_estimado":gasto_minutos,"obras":s.obras,"fila":s.beneficio,"vasos":s.estufa,"melhorias":s.prog.melhorias,"galinhas":s.galinhas,"indicadores":b.indicadores,"estatisticas":s.prog.stats}))
	quit(0)
