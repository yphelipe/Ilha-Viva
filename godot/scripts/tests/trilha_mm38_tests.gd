extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Audio = preload("res://scripts/audio/audio_manager.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const S = preload("res://scripts/sim/seroes.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var erros:=0
func verificar(ok:bool,motivo:String):
	if not ok:
		push_error(motivo)
		erros+=1
func _init():
	call_deferred("rodar")
func rodar():
	var a:=Audio.new()
	root.add_child(a)
	var s=Farm.nova_carreira_configurada(Perfis.criar("historia","classico"))
	a.iniciar({},s.lay)
	var obras:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://audio/ilha/partituras.json"))
	verificar(obras.size()==6+Audio.ALBUM.size() and a._mus.size()==2,"Carregamento por cena")
	for avatar in ["feminino","masculino"]:
		s.avatar=avatar
		for i in 80:
			a.atualizar_abertura(.1,s)
		verificar(a.musica_alvo==Audio.TEMAS[avatar] and a.volume_atual(a.musica_alvo)>.3,"Carta "+avatar)
		a.atualizar(.1,s,false)
		verificar(a.musica_alvo==Audio.TEMAS[avatar],"Mesmo tema ao sair da carta")
	s.prog.historia_vista.append("intro")
	s.minute=670
	s.clima="sol"
	for i in 4:
		s.day=i*s.Defs.DIAS_ESTACAO+1
		for t in 80:
			a.atualizar(.1,s,false)
		verificar(a.musica_alvo==Audio.ESTACOES[i],"Estação %d" % i)
		for nome in a._mus:
			verificar(a.volume_atual(nome)>.3 if nome==a.musica_alvo else a.volume_atual(nome)<.002,"Fade "+nome)
	verificar(not a.selecionar_canto("canto_pomar", s) and not a.selecionar_canto("inverno",s),"Não tocar faixas bloqueadas")
	verificar(a._mus.size()==8, "As seis descobertas começam sem decodificador")
	var c = preload("res://scripts/sim/cancoes_ilha.gd")
	verificar(c.LOCAIS.size()==Audio.CANTOS.size() and Audio.CANTOS.size()==6,"Seis músicas vinculadas ao mapa")
	verificar(Audio.SEROES.size()==8 and S.CAPITULOS.size()==8,"Oito marcos de carreira")
	for id in S.CAPITULOS:
		verificar(("serao_"+id) in Audio.SEROES and obras.has("serao_"+id),"Partitura do serão "+id)
		verificar(not a.selecionar_canto("serao_"+id,s) and not a._mus.has("serao_"+id),"Bloqueio antes de carregar "+id)
	var hashes := {}
	for nome in obras:
		verificar(not hashes.has(obras[nome].sha256),"Faixa inédita "+nome)
		hashes[obras[nome].sha256] = true
		if nome in Audio.CANTOS:
			var local: String = nome.trim_prefix("canto_")
			verificar(c.LOCAIS[local].titulo==obras[nome].titulo,"Partitura "+nome)
			s.prog.stats[c.CHAVE+local]=s.day
		elif nome in Audio.SEROES:
			var id: String = nome.trim_prefix("serao_")
			verificar(S.CAPITULOS[id].titulo==obras[nome].titulo,"Título "+nome)
			for chave in S.CAPITULOS[id].requer:
				s.prog.stats[chave]=1
		if nome in Audio.ALBUM:
			verificar(a.selecionar_canto(nome,s),"Abrir "+nome)
			for i in 12:
				a.atualizar_abertura(.1,s)
			verificar(a.musica_alvo==nome and a._mus[nome].player.playing and a._mus.size()==9,"Tocando "+nome)
		if not a._mus.has(nome) or a._mus[nome].player.stream==null:
			verificar(false,"Faixa não carregada "+nome)
			continue
		var pista:AudioStreamOggVorbis=a._mus[nome].player.stream
		verificar(pista!=null and pista.loop and absf(pista.get_length()-obras[nome].duracao)<.08,"Duração "+nome)
		verificar(FileAccess.get_sha256("res://audio/ilha/"+nome+".ogg")==obras[nome].sha256,"Arquivo "+nome)
	verificar(a.selecionar_canto("",s),"Parar")
	for i in 12:
		a.atualizar_abertura(.1,s)
	verificar(a.musica_alvo=="inverno" and a._mus.size()==8,"Retomar trilha e liberar a memória das descobertas")
	a.fechar_cancioneiro()
	s.clima="chuva"
	a.atualizar(.1,s,false)
	verificar(a.musica_alvo=="musica_dia","Dia de chuva")
	s.minute=1260
	a.atualizar(.1,s,false)
	verificar(a.musica_alvo=="musica_noite","Noite")
	for modo in ["vida_livre","historia"]:
		s=Farm.nova_carreira_configurada(Perfis.criar(modo,"classico",true))
		s.clima="sol"
		a.atualizar(.1,s,false)
		verificar(a.musica_alvo=="primavera","Sem carta "+modo)
	await album(a)
	verificar(a.faltando.is_empty(),"Nenhum áudio ausente")
	for faixa in a._mus.values():
		faixa.player.stop()
	await create_timer(.24).timeout
	a.queue_free()
	await process_frame
	await process_frame
	await create_timer(.25).timeout
	if erros==0:
		print("TRILHA_MM38_OK")
	quit(1 if erros else 0)

func tocar(m: CanvasLayer, nome: String) -> void:
	var b := m.find_child(nome,true,false) as Button
	verificar(b!=null and not b.disabled,"Botão "+nome)
	if b and not b.disabled:
		b.pressed.emit()

func conferir_painel(m: CanvasLayer) -> void:
	var campos := []
	for c in m.corpo.get_children():
		if c is Button or c is Label:
			var r: Rect2 = c.get_rect()
			verificar(Rect2(Vector2.ZERO,m.corpo.size).encloses(r),"Dentro do painel "+c.text)
			if c is Label and c.autowrap_mode!=TextServer.AUTOWRAP_OFF:
				verificar(c.get_line_count()<=c.get_visible_line_count(),"Bilhete visível "+c.text)
			for outro in campos:
				verificar(not r.intersects(outro.get_rect()),"Sobreposição "+c.text+" e "+outro.text)
			campos.append(c)

func album(a: Node) -> void:
	var s := Farm.nova_carreira_configurada(Perfis.criar("vida_livre","classico",true))
	var m := Menu.new()
	root.add_child(m)
	var fonte: Font = load("res://art/fonts/fonte.ttf") if ResourceLoader.exists("res://art/fonts/fonte.ttf") else ThemeDB.fallback_font
	m.abrir(s,fonte,{"vol_musica":0.0})
	m.ouvir_cancao.connect(func(nome: String) -> void: verificar(a.selecionar_canto(nome,s),"Reprodução "+nome))
	var tempo: float = s.minute
	var antes: Dictionary = s.inv.duplicate(true)
	tocar(m,"aba_diario")
	tocar(m,"abrir_colecoes")
	await process_frame
	var direita: float = m.corpo.get_child(0).get_minimum_size().x
	for nome in ["abrir_cancoes","abrir_seroes","abrir_memorias","colecoes_voltar"]:
		var b := m.corpo.get_node(nome) as Button
		verificar(b.position.x>direita and b.get_rect().end.x<=m.corpo.size.x,"Cabeçalho "+nome)
		direita = b.get_rect().end.x
	tocar(m,"abrir_seroes")
	for id in S.CAPITULOS:
		tocar(m,"serao_"+id)
		await process_frame
		conferir_painel(m)
		var botao: Variant = m.corpo.get_node("serao_"+id)
		verificar(botao.dados.sel and botao.dados.icone!=null and botao.dados.icone.get_width()<=42 and botao.dados.icone.get_height()<=42,"Ícone visível "+id)
		verificar(not m.corpo.has_node("serao_ouvir") and m.corpo.get_node("serao_texto").text==S.CAPITULOS[id].pista,"Pista "+id)
		m._tocar_serao(id)
		verificar(a.cancioneiro=="","Sem ação remota "+id)
		# A suíte seroes_tests.gd verifica as ações reais e a persistência.
		for chave in S.CAPITULOS[id].requer:
			s.prog.stats[chave] = 1
		m._ir("seroes")
		await process_frame
		conferir_painel(m)
		verificar(m.corpo.get_node("serao_texto").text==S.CAPITULOS[id].bilhete,"Bilhete "+id)
		tocar(m,"serao_ouvir")
		for i in 12:
			a.atualizar_abertura(.1,s)
		verificar(a.musica_alvo=="serao_"+id and m.corpo.get_node("serao_ouvir").text=="Parar","Ouvir "+id)
		tocar(m,"serao_ouvir")
		verificar(a.cancioneiro=="","Parar "+id)
		tocar(m,"serao_ouvir")
	tocar(m,"seroes_voltar")
	for i in 12:
		a.atualizar_abertura(.1,s)
	verificar(m.aba=="colecoes" and a.cancioneiro=="" and not a._ha_canto() and a.musica_alvo=="primavera","Retorno ao dia sem decodificador do álbum")
	verificar(m.cfg.vol_musica==0.0 and tempo==s.minute and s.inv==antes,"Volume, tempo e itens inalterados")
	m.queue_free()
	await process_frame
