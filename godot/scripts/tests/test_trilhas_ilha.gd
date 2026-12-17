extends SceneTree
const T = preload("res://scripts/ui/trilhas_ilha.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
var lay = preload("res://scripts/sim/layout.gd").carregar()
var day := 1
var loc := "fazenda"
var pe := Vector2i.ZERO
func celula(): return pe
func _centro(c:Vector2i): return Vector2(c*16+Vector2i(8,8))
var inv := {}
var lv := 0
func pesca_liberada(): return lv>0
func nivel(_id): return lv
func _initialize():
	var total := 0
	for i in T.POLOS.size():
		var xy:Array = lay.mundo.destinos[T.POLOS[i]]
		var c := Vector2i(xy[0],xy[1])
		for j in T.vizinhos(i):
			var g := G.new()
			g.definir(self,T.POLOS[j])
			if i not in T.vizinhos(j) or not g.distancias.has(c):
				print("FALHA ",i," ",j)
				quit(1)
				return
			print(i," > ",j," ",g.distancias[c])
			total+=1
	for i in [3,4,7]:
		lv=0
		inv={}
		var p := T.pista(self,i)
		lv=2
		var q := T.pista(self,i)
		inv={"madeira":5,"pedra":3}
		if p==q or q==T.pista(self,i):
			quit(1)
			return
	# Conservar o Mirante da Mata nos testes acima. A Serra é outro alvo.
	for i in [3,4]:
		var g := G.new()
		if i==3:
			g.marcar(self,T.SERRA)
		else:
			g.definir(self,T.POLOS[3])
		if not g.distancias.has(T.celula(self,i)):
			quit(1)
			return
	# A margem leste é visitada uma vez em cada sentido, antes ou depois da ponte.
	for i in [0,3]:
		var g := G.new()
		g.pela_ponte(self,T.celula(self,i),T.POLOS[3-i])
		if g.etapas.size()!=G.NORTE.size()+1 or g.desvio.back()!=T.celula(self,3-i):
			quit(1)
			return
		var vistos := {}
		for c in g.desvio:
			if vistos.has(c):
				print("TRILHA REPETIDA ",c," ",g.desvio)
				quit(1)
				return
			vistos[c]=true
		var rota := g.desvio.duplicate()
		for k in rota.size()-1:
			pe = rota[k]
			if pe in G.NORTE:
				var previa := G.new()
				previa.pela_ponte(self,pe,T.POLOS[3-i])
				if previa.desvio!=rota.slice(k) or previa.etapas.front()==pe:
					print("RECUO AO REABRIR ",pe)
					quit(1)
					return
			if pe==Vector2i(68,2):
				day+=1
			var proximo:Vector2i = rota[k+1]
			var seta := g.indicar(self,false)
			if not G.RUMOS[proximo-pe] in seta or not g.distancias.has(proximo) or not g.distancias.has(pe) or g.distancias[proximo]!=g.distancias[pe]-1:
				print("FALHA DE GUIA ",pe," ",proximo," ",seta)
				quit(1)
				return
		pe = rota.back()
		if not g.indicar(self,false).begins_with("Chegou") or not g.etapas.is_empty():
			quit(1)
			return
		print("DESVIO NORTE ",i," > ",3-i," ",rota.size()-1)
	print("SENTIDOS ",total)
	quit(0 if total==20 else 1)
