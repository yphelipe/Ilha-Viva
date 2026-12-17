extends RefCounted
## Trilhas sobre o terreno da partida. Escolher uma região só muda a prévia.
## Os botões de orientação usam a posição real, inclusive na volta de uma sala.
const Estilo = preload("res://scripts/ui/estilo.gd")
const NOMES := ["Fazenda","Vila","Nascente","Mata dos Baobás","Serra","Vale do Sul","Manguezal","Litoral"]
const CURTOS := ["Fazenda","Vila","Nascente","Mata","Serra","Vale","Mangue","Litoral"]
const POLOS := ["casa","praca","nascente","clareira","cume","fonte","mangue","baixio"]
const LIGACOES := [[0,1],[0,3],[0,5],[1,2],[1,3],[1,7],[2,3],[3,4],[5,6],[6,7]]
const MARCOS := ["Casa","Praça","Nascente","Clareira","Cume da Serra","Fonte do vale","Raízes da Foz","Baixio"]
const SERRA := Vector2i(107,4)
const Pistas = preload("res://scripts/sim/pistas_ilha.gd")
const POCO := Vector2i(57,20)
const FAROL := Vector2i(124,62)
const PIER := Vector2i(123,66)

static func vizinhos(i:int) -> Array:
	var lista := []
	for par in LIGACOES:
		if i in par:
			lista.append(par[1] if par[0]==i else par[0])
	return lista

static func celula(s:Object, i:int) -> Vector2i:
	# O Mirante da Mata continua em "cume" no guia de 50 destinos.
	if i == 4:
		return SERRA
	var xy: Array = s.lay.mundo.destinos[POLOS[i]]
	return Vector2i(xy[0],xy[1])

static func regiao(s:Object, c:Vector2i) -> int:
	if Rect2i(94,0,21,8).has_point(c):
		return 4
	if Rect2i(0,53,23,19).has_point(c):
		return 6
	match s.lay.regiao(c).get("id",""):
		"fazenda", "pasto": return 0
		"vila": return 1
		"nascente": return 2
		"mata_baobas", "riacho", "acampamento": return 3
		"vale_sul", "rancho": return 5
	return 7

static func pista(s:Object,i:int) -> String:
	if i in Pistas.MARCAS:
		return Pistas.pista(s,i)
	match i:
		0: return "Para a Mata, siga pela margem leste do lago e cruze a ponte norte."
		1: return "A praça fica entre a mercearia e a oficina."
		2: return "Siga o curso de água até a roda do moinho."
		5: return "O pomar fica a leste da fonte do vale."
	return "As passarelas da Foz permitem voltar mesmo na maré alta."

static func _marcar(m:Object,c:Vector2i,titulo:String,chegada:String) -> void:
	if m.sim.lay.bloqueada(c):
		m.status.text = "Sem passagem até " + titulo
		return
	m.sim.guia.marcar(m.sim,c,titulo,chegada)
	m.fechar_menu()

static func _norte(s:Object, c:Vector2i, i:int) -> bool:
	var de := regiao(s,c)
	return (i==3 and de==0) or (i==0 and de==3)

static func _guiar(m:Object, i:int) -> void:
	var c:Vector2i = m.sim.celula() if m.sim.loc=="fazenda" else m.sim.lay.portal_sala(m.sim.loc).get("retorno",m.sim.lay.spawn)
	if m.sim.guia.destino==POLOS[i] and not m.sim.guia.etapas.is_empty():
		m.fechar_menu()
	elif _norte(m.sim,c,i):
		m.sim.guia.pela_ponte(m.sim,c,POLOS[i])
		m.fechar_menu()
	elif i == 4:
		_marcar(m,SERRA,MARCOS[i],"Chegou · Mão para cima")
	else:
		m._guiar(POLOS[i])

static func abrir(m:Object, i:int=-1) -> void:
	var carta := Carta.new()
	m.corpo.add_child(carta)
	carta.preparar(m,m.mapa_base,Vector2(256,144))
	carta.name = "CartaTrilhas"
	if i < 0:
		i = regiao(m.sim,carta.jogador)
	carta.alvos.clear()
	for j in NOMES.size():
		carta.alvos[j] = celula(m.sim,j)
		var botao := Estilo.botao(m.corpo,m.fonte,Vector2((j%4)*104,148+floori(j/4.0)*28),
			Vector2(100,25),NOMES[j],_trocar.bind(m,j),false,true)
		botao.name = "trilha_" + POLOS[j]
		if j == i:
			m._marcar(botao,"normal")
	carta.nomes = false
	carta.escolher(carta.alvos[i],"" if i==4 else POLOS[i],false,MARCOS[i],"",_norte(m.sim,carta.jogador,i))
	carta.responder = func(destino:int): _trocar(m,destino)
	var passos := carta.caminho.size()-1
	var distancia := carta.distancia(passos)
	Estilo.rotulo(m.corpo,m.fonte,Vector2(265,0),"Trilhas · "+NOMES[i],carta.AZUL)
	Estilo.rotulo(m.corpo,m.fonte,Vector2(265,14),("Ponte norte" if Vector2i(68,2) in carta.previa.etapas else MARCOS[i])+" · "+distancia,carta.OURO)
	if i == 1:
		Estilo.botao(m.corpo,m.fonte,Vector2(360,29),Vector2(52,25),"Poço",
			_marcar.bind(m,POCO,"Poço da Praça","Chegou · Mão para cima"),false).name="trilha_poco"
	var ir := Estilo.botao(m.corpo,m.fonte,Vector2(264,29),Vector2(92 if i==1 else 148,25),
		"Guiar até "+MARCOS[i],_guiar.bind(m,i),false)
	ir.name = "trilha_guiar"
	ir.disabled = passos < 0
	Estilo.rotulo(m.corpo,m.fonte,Vector2(265,57),"Guiar a partir de onde estou")
	var n := 0
	for j in vizinhos(i):
		var pos := Vector2(264+(n%2)*76,70+floori(n/2.0)*25)
		var b := Estilo.botao(m.corpo,m.fonte,pos,Vector2(72,23),CURTOS[j],_guiar.bind(m,j),false)
		b.name = "ligacao_"+POLOS[j]
		n+=1
	# Os desvios apontam para o lado caminhável de cada interação. Eles não
	# substituem destinos da lista nem revelam o que se descobre no local.
	if i == 7:
		Estilo.botao(m.corpo,m.fonte,Vector2(264,95),Vector2(72,23),"Farol",
			_marcar.bind(m,FAROL,"Farol","Chegou · Suba um passo"),false).name="trilha_farol"
		Estilo.botao(m.corpo,m.fonte,Vector2(340,95),Vector2(72,23),"Píer",
			_marcar.bind(m,PIER,"Píer","Chegou · Mão para o lado"),false).name="trilha_pier"
	elif i == 2:
		Estilo.botao(m.corpo,m.fonte,Vector2(264,95),Vector2(148,23),"Moinho do Ribeirão",
			m._guiar.bind("moinho"),false).name="trilha_moinho"
	Estilo.botao(m.corpo,m.fonte,Vector2(264,120),Vector2(72,24),"Mapa",m._ir.bind("mapa"),false,true).name="trilha_mapa"
	Estilo.botao(m.corpo,m.fonte,Vector2(340,120),Vector2(72,24),"Lista",m._ir.bind("rotas"),false,true).name="trilha_lista"
	m.status.text=pista(m.sim,i)

static func _trocar(m:Object,i:int) -> void:
	if is_instance_valid(m) and m.aba == "trilhas_ilha":
		m._limpa()
		abrir(m,i)

## Panorâmica fixa. O desenho de fundo, o traçado caminhável e a projeção dos
## marcos são os mesmos do mapa com zoom. A lista de oito alvos é própria.
class Carta extends "res://scripts/ui/mapa_ilha.gd":
	var responder: Callable
	const DESVIOS := [Vector2(-9,7),Vector2(-17,7),Vector2(-32,-16),Vector2(-5,7),
		Vector2(6,-6),Vector2(7,-6),Vector2(2,6),Vector2(7,-7)]

	func _atualizar() -> void:
		queue_redraw()

	func _draw() -> void:
		super._draw()
		for j in alvos:
			var txt: String = CURTOS[j]
			var p := tela(alvos[j])
			var largura:float = menu.fonte.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
			var ret := Rect2(p+DESVIOS[j],Vector2(largura+4,13))
			ret.position = ret.position.clamp(Vector2.ZERO,size-ret.size).floor()
			if ret.grow(2).has_point(tela(jogador)):
				ret.position.y = clampf(p.y-18 if ret.position.y>=p.y else p.y+6,0,size.y-ret.size.y)
			etiquetas[j] = ret
			var pos := ret.position + Vector2(2,10)
			draw_string_outline(menu.fonte,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8,3,TINTA)
			draw_string(menu.fonte,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8,OURO if alvos[j]==alvo else Color("fff3cc"))

	func _gui_input(e:InputEvent) -> void:
		if not (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT)):
			return
		if not e.pressed or e.canceled:
			return
		var perto := -1
		var distancia := 11.0
		for j in alvos:
			var d := tela(alvos[j]).distance_to(e.position)
			if d < distancia:
				perto = j
				distancia = d
		if perto < 0:
			for j in etiquetas:
				if etiquetas[j].has_point(e.position):
					perto = j
					break
		if perto >= 0:
			accept_event()
			responder.call_deferred(perto)
