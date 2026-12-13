extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Audio = preload("res://scripts/audio/audio_manager.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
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
	verificar(obras.size()==6+Audio.CANTOS.size() and a._mus.size()==2,"Carregamento por cena")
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
	for nome in obras:
		if nome in Audio.CANTOS:
			var local: String = nome.trim_prefix("canto_")
			verificar(c.LOCAIS[local].titulo==obras[nome].titulo,"Partitura "+nome)
			s.prog.stats[c.CHAVE+local]=s.day
			verificar(a.selecionar_canto(nome,s),"Abrir "+nome)
			for i in 12:
				a.atualizar_abertura(.1,s)
			verificar(a.musica_alvo==nome and a._mus[nome].player.playing and a._mus.size()==9,"Tocando "+nome)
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
