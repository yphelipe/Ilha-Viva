extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const Mem = preload("res://scripts/sim/memoria_presentes.gd")
var checks := 0
var falhas := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func _init() -> void:
	var s = F.new()
	s.inv.truta = 3
	s.inv.nabo = 2
	s.inv.flor = 1
	var st: Dictionary = s.prog.stats
	check(Mem.conhecidos(st,"teo")==0,"sem histórico inicial")
	check(Mem.linhas(st,"teo").size()>0 and int(Mem.linhas(st,"teo")[0].n)==0,"dica não é presente")
	var r: Dictionary = s.presentear("teo","truta")
	check(r.ok and r.reacao=="adora","entrega real")
	var a := Mem.registro(st,"teo","truta")
	check(a.n==1 and a.dia==1 and a.reacao=="adora","memória da reação")
	check(s.inv.truta==2,"consumo único")
	check(not s.presentear("teo","nabo").ok and Mem.registro(st,"teo","nabo").is_empty(),"recusa diária sem descoberta")
	check(Mem.registro(st,"lucia","truta").is_empty(),"preferência individual")
	check(s.presentear("ria","flor").ok and Mem.registro(st,"ria","flor").n==1,"correspondência compartilha memória")
	s.day=2
	s.vizinhos.novo_dia(2)
	check(s.presentear("teo","nabo").ok and Mem.registro(st,"teo","nabo").reacao=="nao_gosta","reação desfavorável também registrada")
	s.day=3
	s.vizinhos.novo_dia(3)
	check(not s.presentear("teo","truta").ok and Mem.registro(st,"teo","truta").n==1,"limite semanal preservado")
	s.day=8
	s.vizinhos.novo_dia(8)
	check(s.presentear("teo","truta").ok,"nova semana")
	check(Mem.registro(st,"teo","truta").n==2 and Mem.registro(st,"teo","truta").dia==8,"atualização do último dia")
	check(Mem.linhas(st,"teo")[0].item=="truta","ordem por recência")
	var save: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var novo = F.new()
	var erro: String = novo.de_dict(save)
	check(erro.is_empty(),"recarga: "+erro)
	check(Mem.registro(novo.prog.stats,"teo","truta").n==2,"histórico preservado")
	check(Mem.conhecidos(novo.prog.stats,"teo")==2,"itens distintos")
	var ruim: Dictionary = save.duplicate(true)
	ruim.progresso.stats[Mem.chave("teo","truta")+"_dia"]=9
	check(not F.new().de_dict(ruim).is_empty(),"data futura inválida")
	ruim=save.duplicate(true)
	ruim.progresso.stats.erase(Mem.chave("teo","truta")+"_r")
	check(not F.new().de_dict(ruim).is_empty(),"trinca incompleta inválida")
	ruim=save.duplicate(true)
	ruim.progresso.stats[Mem.chave("teo","truta")+"_n"]=100
	check(not F.new().de_dict(ruim).is_empty(),"contador sem lastro")
	ruim=save.duplicate(true)
	ruim.progresso.stats["presente_mem_falso"]=1
	check(not F.new().de_dict(ruim).is_empty(),"chave desconhecida")
	var legado: Dictionary = save.duplicate(true)
	for k in legado.progresso.stats.keys():
		if String(k).begins_with(Mem.PREFIXO):
			legado.progresso.stats.erase(k)
	check(F.new().de_dict(legado).is_empty() and Mem.conhecidos(legado.progresso.stats,"teo")==0,"save antigo não inventa história")
	print("MEMORIA_PRESENTES checks=",checks," falhas=",falhas)
	if falhas==0:
		print("MEMORIA_PRESENTES_OK")
	quit(int(falhas>0))
