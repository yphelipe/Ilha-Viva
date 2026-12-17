extends SceneTree
const T = preload("res://scripts/ui/trilhas_ilha.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
var lay = preload("res://scripts/sim/layout.gd").carregar()
var day := 1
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
	print("SENTIDOS ",total)
	quit(0 if total==20 else 1)
