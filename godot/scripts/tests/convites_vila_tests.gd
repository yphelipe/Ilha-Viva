extends SceneTree
## MM51 e MM55-B. Os marcos e estoques são dirigidos. Abertura de cartas, encontro,
## seleção semanal, pagamento e serialização usam os métodos do jogo.
const F = preload("res://scripts/sim/farm_sim.gd")
const C = preload("res://scripts/sim/correio.gd")
const P = preload("res://scripts/sim/pedidos_catalogo.gd")
const T = preload("res://scripts/sim/topicos_vila.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const MARCOS := {
	"lucia_rodela":{"queijaria_obra":1,"queijaria_ultima":8,"queijaria_total":1,"queijaria_destino":1},
	"bento_rancho":{"queijaria_obra":1,"queijaria_ultima":8,"queijaria_total":1,"queijaria_destino":2},
	"lucia_casca":{"frutos_fim":8,"frutos_modo":2},
	"bento_gomos":{"frutos_fim":8,"frutos_modo":1},
	"teo_tabuas":{"secador_base":1,"secador_cobertura":2,"secador_ultimo":8,"secador_ciclos":1},
	"lucia_varal":{"redes_obra":1,"redes_primeira":8,"redes_ultima":8,"redes_total":1},
	"bento_pintos":{"pinto_nasceu":1},
	"teo_adubo":{"semv_dia":3,"semv_rota":1,"semv_a":0,"semv_b":0,"semv_conclusao":8,"semv_premio":1,"plantar":4,"colher":4},
	"teo_racao":{"semv_dia":3,"semv_rota":1,"semv_a":0,"semv_b":0,"semv_conclusao":8,"semv_premio":2,"plantar":4,"colher":4},
	"teo_enseada":{"ler":1,"memoria_lugar_mb_placa_221":8},
	"bento_pedral":{"ler":1,"memoria_lugar_mb_placa_222":8},
	"lucia_rancho_mudas":{"ler":2,"memoria_lugar_vs_cais":8,"memoria_lugar_vs_rede":8},
}
var checks := 0
var erros := 0
var entregas := 0
var conversas := 0

func _init() -> void:
	call_deferred("rodar")

func teste(ok: bool, detalhe: String) -> void:
	checks += 1
	if not ok:
		erros += 1
		push_error(detalhe)

func encontrar(s: Object, id: String) -> void:
	s.minute = 600
	s.facing = "cima"
	if id == "teo":
		s.loc = "fazenda"
		s.vizinhos.estado.teo.presente = true
		s.vizinhos.estado.teo.pos = F._centro(Vector2i(58,21))
		s.pos = F._centro(Vector2i(58,22))
	else:
		s.loc = "mercearia" if id=="lucia" else "oficina"
		s.pos = F._centro(Vector2i(4,8) if id=="lucia" else Vector2i(8,7))

func oferta(s: Object, dono: String, id: String) -> Dictionary:
	for o in P.ofertas(s,dono):
		if o.id == id:
			return o
	return {}

func recarga(s: Object, id: String) -> Object:
	var novo := F.new()
	var erro := novo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	teste(erro=="" and novo.prog.stats==s.prog.stats and novo.pedido==s.pedido,id+" recarga "+erro)
	return novo

func ensaiar(chave: String) -> void:
	var id := "convite_"+chave
	var evento := C.LIDA+id
	var dono := chave.get_slice("_",0)
	var s: Object = F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico"))
	s.day = 8
	s.prog.stats.vara_entregue = 1
	C.amanhecer(s)
	teste(not s.ler_carta(id).ok, id+" sem atividade")
	s.prog.stats.merge(MARCOS[chave])
	s.dormir(false)
	var novas: Array = s.correspondencias().filter(func(c):return c.id.begins_with("convite_"))
	teste(novas.size()==1 and novas[0].id==id and novas[0].dia==9 and not novas[0].lida,id+" só o ramo escolhido")
	teste(C.amanhecer(s)==0,id+" sem repetição")
	s = recarga(s,id)
	var pedido: Dictionary
	for registro in P.dados()[dono]:
		if registro.id == id:
			pedido = registro
	if pedido.is_empty():
		teste(false,id+" pedido correspondente ausente")
		return
	s.inv[pedido.item] = int(pedido.qtd)
	teste(oferta(s,dono,id).is_empty() and T.disponivel(s.prog.stats,dono,9).get("id","")!=evento,id+" demanda aguarda leitura")
	s.pedido = {"item":"nabo","qtd":4,"dia":8,"prazo":14,"feito":false,"morador":"lucia"}
	var ativo: Dictionary = s.pedido.duplicate()
	var estoque: Dictionary = s.inv.duplicate()
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._abrir_correio()
	await process_frame
	var botao: Button = menu.find_child("carta_"+id,true,false)
	teste(botao!=null,id+" nova carta no Diário")
	if botao!=null:
		botao.emit_signal("pressed")
	await process_frame
	var corpo: Label = menu.find_child("carta_texto",true,false)
	teste(corpo!=null and corpo.get_line_count()*corpo.get_line_height()<=100 and corpo.text==novas[0].texto,id+" texto integral")
	menu.queue_free()
	await process_frame
	s._atualiza_pedido()
	teste(s.pedido==ativo and s.inv==estoque and s.prog.stats.get(evento)==9,id+" leitura preserva estoque e pedido")
	teste(oferta(s,dono,id)==pedido,id+" oferta viável")
	s = recarga(s,id)
	var falas: Dictionary = T.TOPICOS[evento]
	teste(falas.size()==2 and falas.has(dono),id+" duas reações")
	for npc in falas:
		teste(T.disponivel(s.prog.stats,npc,12).get("id","")==evento and T.disponivel(s.prog.stats,npc,13).get("id","")!=evento,id+" janela de quatro dias")
		encontrar(s,npc)
		var fala: Dictionary = s.conversar_com(npc)
		teste(fala.texto==falas[npc] and fala.pontos==20,id+" encontro "+npc+" "+fala.texto)
		if fala.texto==falas[npc]:
			conversas += 1
	s = recarga(s,id)
	s.day = 10
	teste(not s.ler_carta(id).nova and s.prog.stats[evento]==9,id+" releitura sem reinício")
	for npc in falas:
		teste(T.disponivel(s.prog.stats,npc,10).get("id","")!=evento,id+" comentário único por pessoa")
	s.vizinhos._ganha(dono,100)
	teste(P.dados()[dono].filter(func(e): return e.item==pedido.item and e.qtd==pedido.qtd).size()==1,id+" combinação exclusiva")
	var antes: Dictionary = s.prog.stats.duplicate()
	s._gera_pedido(dono)
	teste(antes==s.prog.stats,id+" consulta preserva preferência")
	# Só o autor tem 100 pontos. A mesa de ofertas muda com a estação.
	s.day = 15
	s._atualiza_pedido()
	if s.pedido.get("item","")!=pedido.item or s.pedido.qtd!=pedido.qtd or s.dono_pedido(s.pedido)!=dono:
		teste(false,id+" não saiu no giro semanal")
		return
	teste(s.prog.stats.get(C.QUADRO+id)==15,id+" publicado na primeira vez do autor")
	s = recarga(s,id)
	var invalido: Dictionary = s.para_dict().duplicate(true)
	invalido.progresso.stats[C.QUADRO+id] = 8
	teste(s.de_dict(invalido)!="" and s.prog.stats.get(C.QUADRO+id)==15,id+" recusa publicação antes da leitura")
	var ouro: int = s.gold
	var premio: int = F.recompensa_pedido(s.pedido)
	s.loc = "casa"
	teste(not s.entregar_pedido(dono).ok and s.gold==ouro,id+" recusa remota")
	encontrar(s,dono)
	var estoque_antes: int = int(s.inv.get(String(pedido.item),0))
	var r: Dictionary = s.entregar_pedido(dono)
	# Valida débito exato sem supor inventário inicialmente zerado (ex.: carpa do Teo).
	teste(r.ok and s.gold==ouro+premio and estoque_antes>=int(pedido.qtd) and int(s.inv.get(String(pedido.item),0))==estoque_antes-int(pedido.qtd),id+" entrega "+str(r))
	if r.ok:
		entregas += 1
	s = recarga(s,id)
	encontrar(s,dono)
	s.inv[pedido.item] = int(pedido.qtd)
	teste(not s.entregar_pedido(dono).ok and s.gold==ouro+premio and s.inv[pedido.item]==pedido.qtd,id+" sem segundo prêmio")

func testar_rotacao() -> void:
	var s: Object = F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico"))
	for dono in P.MORADORES:
		s.vizinhos._ganha(dono,100)
		for e in P.dados()[dono]:
			s.inv[e.item] = 10
			if e.id.begins_with("convite_"):
				s.prog.stats[C.CHEGOU+e.id] = 8
				s.prog.stats[C.LIDA+e.id] = 9
	var postados := {}
	for semana in MARCOS.size():
		s.day = 15 + 7*semana
		s._atualiza_pedido()
		var dono: String = s.dono_pedido(s.pedido)
		teste(dono==["bento","teo","lucia"][semana%3],"vez do morador "+dono)
		for k in s.prog.stats:
			if k.begins_with(C.QUADRO) and s.prog.stats[k]==s.day:
				teste(not postados.has(k),"preferência única "+k)
				postados[k] = s.day
		teste(postados.size()==semana+1,"uma oferta por semana")
		s = recarga(s,"giro "+str(semana))
	# Todas as prioridades gastas. A regra anterior volta a decidir.
	s.day += 7
	var opcoes := P.ofertas(s,"bento")
	teste(P.escolher(s,opcoes)==opcoes[(s.day*7919+13)%opcoes.size()],"retorno ao giro comum")

func rodar() -> void:
	testar_rotacao()
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(C.ARQUIVO))
	for invalida in [null,{},{"id":"ouro","valor":1},{"id":"semv_premio","valor":1.5},{"id":"frutos_modo","valor":3}]:
		catalogo.cartas[-1].escolha = invalida
		teste(C.validar_catalogo(catalogo)!="","recusa escolha "+str(invalida))
	for chave in MARCOS:
		await ensaiar(chave)
	print("CONVITES_VILA checks=",checks," falhas=",erros," falas=",conversas," entregas=",entregas)
	if erros==0:
		print("CONVITES_VILA_OK")
	quit(1 if erros else 0)
