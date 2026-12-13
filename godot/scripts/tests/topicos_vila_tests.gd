extends SceneTree
const T = preload("res://scripts/sim/topicos_vila.gd")
const F = preload("res://scripts/sim/farm_sim.gd")
var checks := 0
var falhas := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		push_error(msg)
		falhas += 1

func _init() -> void:
	var st := {"colher":1}
	T.registrar(st,"colher",5)
	check(T.validar(st,5),"registro válido")
	check(T.disponivel(st,"lucia",4).is_empty(),"não antecipar")
	check(T.disponivel(st,"lucia",5).id=="colher","primeira colheita")
	check(T.disponivel(st,"lucia",8).id=="colher","janela inclusiva até terceiro dia")
	check(T.disponivel(st,"lucia",9).is_empty(),"expira no quarto dia")
	check(T.disponivel(st,"teo",5).is_empty(),"interesse individual")
	var fala := {"texto":"base","pontos":20}
	check(T.aplicar(st,"lucia",6,fala),"escolher fala contextual")
	check(fala.texto.contains("colheita") and fala.pontos==20,"sem bônus de amizade")
	check(not T.aplicar(st,"lucia",6,fala),"não repetir")
	check(T.disponivel(st,"bento",6).id=="colher","memória por morador")
	var copia: Dictionary = JSON.parse_string(JSON.stringify(st))
	check(T.validar(copia,6) and T.disponivel(copia,"lucia",6).is_empty(),"persistência por JSON")
	st.colher = 2
	T.registrar(st,"colher",9)
	check(st.topico_inicio_colher==5,"repetição não reabre janela")
	st.pescou = 1
	T.registrar(st,"pescou_bagre",7)
	check(T.disponivel(st,"teo",7).id=="pescou","evento por espécie normalizado")
	st.cozinhou = 1
	T.registrar(st,"cozinhou_omelete",8)
	check(T.disponivel(st,"teo",8).id=="cozinhou","mais recente tem prioridade")
	var adulterado := st.duplicate()
	adulterado.topico_lido_pescou_teo = 6
	check(not T.validar(adulterado,8),"leitura antes do acontecimento")
	adulterado = st.duplicate()
	adulterado.topico_inicio_cozinhou = 10
	check(not T.validar(adulterado,8),"data futura")
	adulterado = st.duplicate()
	adulterado.topico_lido_colher_teo = 6
	check(not T.validar(adulterado,8),"destinatário inválido")
	adulterado = st.duplicate()
	adulterado.topico_lido_pescou_teo = 11
	check(not T.validar(adulterado,11),"leitura após expiração")
	check(T.validar({"colher":42},80),"save legado sem datas")
	var legado := {"colher":42}
	T.registrar(legado,"colher",80)
	check(not legado.has("topico_inicio_colher"),"não inventar passado")
	# Integração com o dispatcher real e com a recarga do save, sem forjar um teste de colheita física.
	var sim = F.new()
	sim.day = 5
	sim._ev("colher")
	check(sim.prog.stats.get("topico_inicio_colher",0)==5,"evento da FarmSim registrado")
	var novo = F.new()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(sim.para_dict())))
	check(erro.is_empty(),"save com memória: "+erro)
	check(T.disponivel(novo.prog.stats,"lucia",5).get("id","")=="colher","memória recarregada")
	# A chamada de teste remoto não pode gastar a fala contextual.
	novo.conversar_com("lucia")
	check(T.disponivel(novo.prog.stats,"lucia",5).get("id","")=="colher","sem consumo remoto")
	# Balcão real utilizado pelos testes de Voltas (MM26).
	novo.day = 6
	novo.vizinhos.novo_dia(6)
	novo.loc = "mercearia"
	novo.minute = 600
	novo.pos = F._centro(Vector2i(4,8))
	novo.facing = "cima"
	check(novo._perto_do_morador("lucia"),"encontro presencial")
	var r: Dictionary = novo.conversar_com("lucia")
	check(r.texto.contains("primeira colheita") and r.pontos==20,"fala no diálogo real")
	check(T.disponivel(novo.prog.stats,"lucia",6).is_empty(),"fala consumida")
	for evento in ["colher_fruta","iniciou_composto","pinto_cresceu","feira_podio"]:
		var s = F.new()
		s.day=68
		s._ev(evento)
		var copia_sim = F.new()
		check(copia_sim.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="","salva evento "+evento)
		var mem: Dictionary = copia_sim.prog.stats
		for id in ["lucia","bento","teo"]:
			var interessado: bool = T.TOPICOS[evento].has(id)
			var resp := {"texto":"base","pontos":20}
			check(T.disponivel(mem,id,67).is_empty() and T.disponivel(mem,id,72).is_empty(),"janela "+evento)
			check(T.aplicar(mem,id,69,resp)==interessado and resp.pontos==20,"morador "+id+" "+evento)
			check((resp.texto!="base")==interessado and not T.aplicar(mem,id,70,resp),"reação única "+id)
		check(T.validar(mem,70),"memórias válidas "+evento)
		var passado := {evento:2}
		T.registrar(passado,evento,70)
		check(not passado.has(T.INICIO+evento),"nenhuma fala retroativa")
	print("TOPICOS_VILA checks=",checks," falhas=",falhas)
	if falhas==0:
		print("TOPICOS_VILA_OK")
	quit(int(falhas>0))
