extends "inicio_oficios.gd"
## godot --headless --path godot -s "$PWD/tools/inicio_pesca.gd"
## A segunda rota usa a vara de Teo e o minijogo de linha. As chamadas da
## vista simulam a pressão de A, sem injetar o resultado, o horário ou a isca.
const P=preload("res://scripts/ui/pesca_view.gd")
const FPS:=60.0
var lances:=0
var capturas:=0

func aprender():
	assert(s.day==2 and s.clima=="chuva" and not s.pesca_liberada())
	ir(Vector2i(60,12))
	andar(Vector2i.UP)
	assert(s.loc=="teo",str([s.loc,s.minute]))
	andar(Vector2i.RIGHT,4)
	andar(Vector2i.UP,2)
	assert(s.contexto().tipo=="conversar" and s.contexto().morador=="teo")
	assert(s.usar().ok)
	s.conversar_com("teo")
	assert(s.pesca_liberada() and s.prog.historia_pendente("teo_pesca"))
	s.prog.concluir_historia("teo_pesca")
	andar(Vector2i.DOWN,2)
	andar(Vector2i.LEFT,4)
	andar(Vector2i.DOWN)
	assert(s.loc=="fazenda")

func peixes()->int:
	var n:=0
	for id in V.PEIXES:
		n+=s.inv.get(id,0)
	return n

func pescar(meta:int):
	ir(Vector2i(27,14))
	s.facing="dir"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var limite:int=s.prog.limite_pesca()
	for i in limite:
		if peixes()>=meta:
			break
		var n:=peixes()
		assert(s.contexto().tipo=="pescar" and s.usar().ok)
		lances+=1
		var p:=P.new()
		root.add_child(p)
		p.abrir(s,ThemeDB.fallback_font,F._centro(s.alvo()))
		p._process(p.espera)
		assert(p.fase==P.Fase.MORDIDA)
		p._process(0.2)
		p.apertar()
		assert(p.fase==P.Fase.DUELO)
		# Mesma estratégia de acompanhamento do teste de cena qa_play.
		for f in int(25*FPS):
			if p.fase!=P.Fase.DUELO:
				break
			p.segurar(p.duelo.centro_zona()+p.duelo.zona_vel*0.2<p.duelo.peixe)
			p._process(1.0/FPS)
		assert(p.fase==P.Fase.FIM)
		var ganhou:bool=p.duelo.estado=="ganhou"
		assert(p.resultado.ok==ganhou and peixes()==n+int(ganhou))
		if ganhou:
			capturas+=1
		var duracao:float=p.espera+0.2+p.duelo.tempo+1.2
		p._process(1.2)
		tempo(duracao)
	assert(peixes()==meta and s.pescas_hoje<=limite,str([s.day,s.pescas_hoje,s.inv]))

func carreira(perfil:String,avatar:String):
	var inicio:=passos
	var salvos:=recargas
	s=F.nova_carreira_configurada(F.Perfis.criar("historia" if avatar=="masculino" else "vida_livre",perfil,true))
	s.avatar=avatar
	assert(s.day==1 and not s.pesca_liberada() and peixes()==0)
	for id in ["flor","madeira","pedra","milho",Q.QUEIJO]:
		assert(s.inv.get(id,0)==0)
	for c in [Vector2i(15,18),Vector2i(16,18),Vector2i(22,18),Vector2i(24,18)]:
		acao(c,"colher_flor")
	assert(s.inv.flor==4)
	materiais("madeira",6)
	materiais("pedra",3)
	quadro()
	assert(V.iniciar(s,2) and not V.trocar(s,2))
	acao(S.ESQ,"secador_base")
	acao(S.DIR,"secador_cobrir")
	dormir()
	aprender()
	pescar(4)
	dormir()
	assert(s.day==3 and s.pesca_liberada() and peixes()==4)
	pescar(8)
	quadro()
	var oferta:=V.oferta(s,2)
	assert(oferta.motivo=="" and oferta.sai.flor==4)
	assert(V.trocar(s,2,oferta))
	assert(peixes()==0 and s.inv.get("flor",0)==0 and s.inv[Q.QUEIJO]==1 and s.inv.milho==2)
	reabrir()
	assert(not V.trocar(s,2,oferta))
	acao(Q.PRENSA,"queijaria_instalar")
	acao(Q.PRENSA,"queijaria_prensar")
	acao(S.ESQ,"secador_milho")
	dormir()
	assert(Q.estado(s)=="curando" and S.estado(s)=="pronto")
	acao(S.ESQ,"secador_recolher")
	acao(S.ESQ,"secador_milho")
	dormir()
	assert(Q.estado(s)=="pronto" and S.estado(s)=="pronto")
	acao(S.ESQ,"secador_recolher")
	assert(s.inv.racao==36 and V.estado(s)=="ativo")
	acao(Q.PRENSA,"queijaria_retirar")
	acao(Q.LOJA,"queijaria_vender")
	quadro()
	assert(V.avancos(s.prog.stats)==[1,2] and V.retirar(s,1))
	var texto:=bilhete(1)
	reabrir()
	assert(s.day==5 and s.inv.adubo==3 and V.estado(s)=="recebido" and recargas-salvos==6)
	print("INICIO_PESCA ",perfil," ",avatar," dia=",s.day," minuto=",int(s.minute),
		" passos=",passos-inicio," troca=",oferta.sai)
	assert(proxima_semana(2,1,texto))
	concluidas+=1

func rodar():
	for perfil in ["desafio","classico","tranquilo"]:
		for avatar in ["masculino","feminino"]:
			carreira(perfil,avatar)
	if concluidas==6 and capturas==48:
		print("INICIO_PESCA_OK partidas=",concluidas," passos=",passos," lances=",lances,
			" capturas=",capturas," recargas=",recargas)
		quit()
	else:
		quit(1)
