extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const M = preload("res://scripts/sim/moradores.gd")
const Mem = preload("res://scripts/sim/memoria_presentes.gd")
const P = preload("res://scripts/sim/prosa_vila.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
var checks := 0
var falhas := 0
var pares := 0
var unicas := {}

func verificar(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func _rotina(id: String) -> void:
	var v := M.new(null)
	var textos := {}
	var novo := M.new(null)
	verificar(novo.conversar(id,1,0,"sol").texto == P.APRESENTACAO[id],id+" se apresenta")
	for i in 24:
		verificar(novo.conversar(id,1,0,"sol").texto != P.APRESENTACAO[id],id+" não se reapresenta")
	v.amizades[id].pontos = 300
	for dia in range(1,13):
		v.novo_dia(dia)
		var r := v.conversar(id,dia,0,"chuva")
		verificar(r.pontos == 20 and r.tier == "amigo",id+" sem alteração no bônus")
		textos[r.texto] = true
	verificar(textos.size()==12,id+" variedade em doze visitas diárias")
	verificar(textos.has(P.CLIMA[id].chuva) and textos.has(P.ESTACOES[id][0]),id+" clima e estação")
	verificar(textos.has(P.INTERIOR[id][0]) and textos.has(P.HISTORIAS[id].amigo[1]),id+" profissão e confiança")
	var copia := M.new(null)
	copia.de_dict(JSON.parse_string(JSON.stringify(v.para_dict())))
	verificar(v.conversar(id,12,0,"chuva") == copia.conversar(id,12,0,"chuva"),"ordem após recarga "+id)
	var data: Array = M.DADOS[id].aniversario
	var dia_niver: int = data[0]*F.Defs.DIAS_ESTACAO + data[1] + 112
	v.novo_dia(dia_niver)
	verificar(v.conversar(id,dia_niver,data[0],"sol").texto==P.ANIVERSARIO[id],"aniversário no 2º ano "+id)
	verificar(v.conversar(id,dia_niver,data[0],"sol").texto!=P.ANIVERSARIO[id],"uma vez no dia "+id)
	for nivel in M.DADOS[id].falas:
		for linha in P.HISTORIAS[id][nivel]:
			verificar(not unicas.has(linha), "repetição entre moradores ou níveis")
			unicas[linha] = true
	for tempo in F.Defs.CLIMAS:
		verificar(P.CLIMA[id].has(tempo),id+" "+tempo)
	verificar(P.ESTACOES[id].size()==4,id+" ano completo")

func _lugar() -> void:
	var v := M.new(null)
	v.estado.teo.presente = true
	for parada in P.PONTOS_TEO:
		v.estado.teo.pos = M._centro(parada)
		v.amizades.teo.conversas = 3
		v.estado.teo.caminho = [parada + Vector2i.LEFT]
		verificar(v.conversar("teo",1,0,"sol").texto==P.RUA.teo[0],"não dar a chegada por feita")
		v.estado.teo.caminho = []
		v.amizades.teo.conversas = 3
		verificar(v.conversar("teo",1,0,"sol").texto==P.PONTOS_TEO[parada][0],"parada "+str(parada))
	v.amizades.teo.conversas = 4
	var feira := {"barracas":[{"dono":"teo","fala":"Dia de feira"}]}
	verificar(v.conversar("teo",1,0,"sol",feira).texto=="Dia de feira","prioridade da barraca")

func _presentes(id: String) -> void:
	for item in P.PRESENTES[id]:
		pares += 1
		var v := M.new(null)
		var r := v.presentear(id,item,1,0,1)
		var linhas: Array = P.PRESENTES[id][item]
		verificar(r.ok and r.texto==linhas[0],id+" entrega de "+item)
		verificar(r.pontos == {"adora":80,"gosta":45,"neutro":20,"nao_gosta":-20}[r.reacao],"pontos do gosto")
		var stats := {}
		Mem.registrar(stats,id,item,r.reacao,1)
		verificar(Mem.reencontro(stats,id,1,"base")=="base","sem antecipar")
		verificar(Mem.reencontro(stats,id,2,"base")==linhas[1],"dia seguinte de "+item)
		verificar(Mem.reencontro(stats,id,3,"base")=="base","sem data inventada")
		verificar(Mem.reencontro(stats,id,2,P.ANIVERSARIO[id])==P.ANIVERSARIO[id],"aniversário não é fala comum")
		verificar(Mem.reencontro(stats,"ria",2,"base")=="base","memória pessoal")
		for linha in linhas:
			verificar(not unicas.has(linha),"resposta exclusiva "+item)
			unicas[linha] = true
	verificar(Mem.reencontro({},id,2,"base")=="base","sem inventar presente em save antigo")

func _balcao() -> void:
	var s := F.new()
	s.loc = "mercearia"
	s.minute = 600
	s.pos = F._centro(Vector2i(4,8))
	s.facing = "cima"
	s.inv.flor = 1
	verificar(s.contexto().get("morador")=="lucia","Lúcia no balcão da mercearia")
	var d := Dialogo.new()
	root.add_child(d)
	d.abrir(s, ThemeDB.fallback_font, "lucia")
	d.opcoes.get_node("presentear").pressed.emit()
	d.opcoes.get_node("dar_flor").pressed.emit()
	verificar(d.texto.text.contains(P.PRESENTES.lucia.flor[0]) and s.inv.flor==0,"entrega na interface")
	d.queue_free()
	s.dormir(false)
	s.loc = "mercearia"
	s.minute = 600
	s.pos = F._centro(Vector2i(4,8))
	s.facing = "cima"
	var t := F.new()
	verificar(t.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="","recarga antes da visita")
	verificar(t._perto_do_morador("lucia"),"balcão válido depois da recarga")
	var retorno := Dialogo.new()
	root.add_child(retorno)
	retorno.abrir(t, ThemeDB.fallback_font, "lucia")
	verificar(retorno.texto.text.contains(P.PRESENTES.lucia.flor[1]),"lembrança no reencontro "+retorno.texto.text)
	verificar(t.vizinhos.amizades.lucia.pontos==60 and t.inv.flor==0,"20 + 20 + 20, sem flor extra")
	retorno.queue_free()
	verificar(t.de_dict(JSON.parse_string(JSON.stringify(t.para_dict())))=="","recarga depois da visita")
	var segunda := t.conversar_com("lucia")
	verificar(segunda.pontos==0 and segunda.texto!=P.PRESENTES.lucia.flor[1],"sem repetir após recarga")
	s._ev("colher")
	verificar(s.conversar_com("lucia").texto.contains("primeira colheita"),"marco único tem preferência")

func rodar() -> void:
	for id in P.HISTORIAS:
		_rotina(id)
		_presentes(id)
	_lugar()
	_balcao()
	await process_frame
	print("PROSA_VILA checks=",checks," falhas=",falhas," pares=",pares)
	if falhas==0:
		print("PROSA_VILA_OK")
	quit(int(falhas>0))
