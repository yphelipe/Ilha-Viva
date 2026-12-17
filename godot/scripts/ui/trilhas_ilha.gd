extends RefCounted
## Os polos são marcos caminháveis do mundo atual. Não há teleporte.
const Estilo = preload("res://scripts/ui/estilo.gd")
const NOMES := ["Fazenda","Vila","Nascente","Mata dos Baobás","Serra","Vale do Sul","Manguezal","Litoral"]
const POLOS := ["casa","praca","nascente","clareira","cume","fonte","mangue","baixio"]
const LIGACOES := [[0,1],[0,3],[0,5],[1,2],[1,3],[1,7],[2,3],[3,4],[5,6],[6,7]]
const MARCOS := ["Casa","Praça","Nascente","Clareira","Mirante da Mata","Fonte do vale","Raízes da Foz","Baixio"]

static func vizinhos(i:int) -> Array:
	var lista := []
	for par in LIGACOES:
		if i in par:
			lista.append(par[1] if par[0]==i else par[0])
	return lista

static func pista(s:Object,i:int) -> String:
	match i:
		7:
			if not s.pesca_liberada(): return "Píer • Procure Teo para ganhar a vara."
			if int(s.inv.get("madeira",0))<5: return "Píer • Junte 5 madeiras para examinar o cais."
			return "Píer • A maré baixa revela marcas nos pilares."
		4:
			if s.nivel("coleta")<2: return "Gruta • Alcance o nível 2 de coleta."
			if int(s.inv.get("pedra",0))<3: return "Gruta • Separe 3 pedras para comparar as marcas."
			return "Gruta • As marcas se repetem na encosta do mirante."
		3:
			if s.nivel("coleta")<1: return "Trilha • Alcance o nível 1 de coleta."
			if int(s.inv.get("madeira",0))<2: return "Trilha • Leve 2 madeiras para reconhecer a casca."
			return "Trilha • A casca clara é a pista da clareira."
	return ""

static func abrir(m:Object,i:int=0) -> void:
	Estilo.rotulo(m.corpo,m.fonte,Vector2.ZERO,"Trilhas da ilha  /  Escolha uma região")
	for j in NOMES.size():
		var b := Estilo.botao(m.corpo,m.fonte,Vector2((j%4)*104,17+floori(j/4.0)*27),Vector2(101,25),NOMES[j],_trocar.bind(m,j),false)
		b.disabled = i==j
	Estilo.rotulo(m.corpo,m.fonte,Vector2(0,75),"De %s • toque para guiar a partir de onde você está" % NOMES[i])
	var n := 0
	for j in vizinhos(i):
		Estilo.botao(m.corpo,m.fonte,Vector2(n*104,93),Vector2(101,26),NOMES[j],m._guiar.bind(POLOS[j]),false)
		n+=1
	Estilo.rotulo(m.corpo,m.fonte,Vector2(0,129),pista(m.sim,i),Color("ffce63"))
	Estilo.botao(m.corpo,m.fonte,Vector2(0,164),Vector2(176,28),"Guiar até "+MARCOS[i],m._guiar.bind(POLOS[i]),false)
	Estilo.botao(m.corpo,m.fonte,Vector2(220,164),Vector2(90,28),"Mapa",m._ir.bind("mapa"),false)
	Estilo.botao(m.corpo,m.fonte,Vector2(316,164),Vector2(96,28),"Voltar",m._ir.bind("rotas"),false)

static func _trocar(m:Object,i:int) -> void:
	m._limpa()
	abrir(m,i)
