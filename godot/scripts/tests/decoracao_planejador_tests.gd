extends SceneTree
const Layout = preload("res://scripts/sim/layout.gd")
const P = preload("res://scripts/sim/decoracao_planejador.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	var l: Object = Layout.carregar()
	var a: Array = [Vector2i.ZERO, Vector2i.RIGHT]
	var r: Dictionary = P.planejar(l,"casa",Vector2i(6,8),a,[])
	check(r.ok and r.ocupacao.size() == 2 and r.colisao.is_empty(),"tapete não vira colisor")
	check(not P.planejar(l,"casa",Vector2i(1,4),a,[]).ok,"não sobrepor cama fixa")
	check(not P.planejar(l,"casa",Vector2i(8,9),[Vector2i.ZERO],[]).ok,"spawn reservado")
	check(not P.planejar(l,"casa",Vector2i(7,11),[Vector2i.ZERO],[]).ok,"soleira reservada")
	check(not P.planejar(l,"casa",Vector2i(0,0),a,[]).ok,"parede não é piso")
	check(not P.planejar(l,"casa",Vector2i(6,8),a,[Vector2i.UP]).ok,"máscara sólida fora da área")
	check(not P.planejar(l,"casa",Vector2i(6,8),[Vector2i.ZERO,Vector2i.ZERO],[]).ok,"máscara duplicada")
	var r2: Dictionary = P.planejar(l,"casa",Vector2i(6,8),a,[],r.ocupacao,[])
	check(not r2.ok,"não sobrepor outra decoração")
	var prev: Array = [Vector2i(7,8)]
	var copia: Array = prev.duplicate()
	P.planejar(l,"casa",Vector2i(6,8),a,[],prev,[])
	check(prev == copia,"planejamento é consulta pura")
	var fixture = Layout.new()
	fixture.interior = {"w":7,"h":5,"rows":["#######","#ff#ff#","#fffff#","#ff#ff#","##f####"],"objetos":[],"spawn":[2,3],"saida":[[2,4]]}
	check(P.planejar(fixture,"casa",Vector2i(3,2),[Vector2i.ZERO],[]).ok,"tapete conserva corredor")
	var bloqueio: Dictionary = P.planejar(fixture,"casa",Vector2i(3,2),[Vector2i.ZERO],[Vector2i.ZERO])
	check(not bloqueio.ok and bloqueio.motivo == "circulacao_bloqueada","sólido não isola outro ambiente")
	var outra = Layout.new()
	outra.interior = {"w":7,"h":5,"rows":["#######","#ff#ff#","#fffff#","#ff#ff#","#####f#"],"objetos":[],"spawn":[2,3],"saida":[[5,4]]}
	var porta: Dictionary = P.planejar(outra,"casa",Vector2i(3,2),[Vector2i.ZERO],[Vector2i.ZERO])
	check(not porta.ok and porta.motivo == "saida_bloqueada","não isolar a única saída")
	var canto: Dictionary = P.planejar(fixture,"casa",Vector2i(1,1),[Vector2i.ZERO],[Vector2i.ZERO])
	check(canto.ok and canto.colisao == [Vector2i(1,1)],"móvel sólido válido em canto livre")
	print("DECORACAO_PLANEJADOR checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("DECORACAO_PLANEJADOR_OK")
	quit(0 if falhas == 0 else 1)
