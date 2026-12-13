extends RefCounted
## No mesmo plano de casa_d. Tudo fica sobre a parede, antes dos pés
## do jogador. A janela não ocupa piso nem altera os sólidos da sala.
const Art = preload("res://scripts/art.gd")
const D = preload("res://scripts/sim/defs.gd")
const J = preload("res://scripts/sim/janela.gd")
const CASA := "sprites/interior_casa_d"
const VIDROS := [Rect2(117,20,9,7),Rect2(130,20,9,7),Rect2(117,30,9,8),Rect2(130,30,9,7)]
const APOIOS := [Vector2(114,43), Vector2(142,43)]
# Linhas de terra que ficam dentro do vaso em cada estágio usado.
# Um corte único deixaria o torrão da mandioca flutuando no ar.
const ENTERRAR := {
	"nabo": [2,1,3], "batata_doce": [2,1,9], "tomate": [3,3,3],
	"milho": [7,8,5], "mandioca": [6,8,7], "abobora": [9,7,6]
}
var grupo: Node2D
var plantas: Array[Sprite2D] = []
var _solos: Array[Sprite2D] = []
var _vasos: Array[Sprite2D] = []
var _vidros: Array[Sprite2D] = []
var _gotas: Array[Sprite2D] = []
var _fase := 0.0
var _estados := ["",""]
var _culturas := ["",""]

func _peca(nome: String, pos: Vector2, recorte: Rect2, arte := CASA) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = nome
	sp.centered = false
	sp.position = pos
	if arte != "":
		sp.texture = Art.tex(arte)
	if recorte.has_area():
		sp.region_enabled = true
		sp.region_rect = recorte
	grupo.add_child(sp)
	return sp

func montar(no: Node2D, sim: Object) -> void:
	if is_instance_valid(grupo):
		return
	grupo = Node2D.new()
	grupo.name = "JanelaDeAlmir"
	grupo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	no.add_child(grupo)
	_vidros.clear()
	_gotas.clear()
	_solos.clear()
	_vasos.clear()
	plantas.clear()
	for i in VIDROS.size():
		var r: Rect2 = VIDROS[i]
		_vidros.append(_peca("Vidro%d" % i, r.position, r))
		# O reflexo é o próprio vidro, mais claro. Não cruza a esquadria.
		var gota := _peca("Gota%d" % i, r.position, Rect2(118,20,1,2))
		gota.self_modulate = Color(1.42,1.25,1.18,0.80)
		_gotas.append(gota)
	for i in 2:
		var p: Vector2 = APOIOS[i]
		# Corpo dos potes da prateleira da cabana, sem tampa. A borda
		# frontal esconde o torrão de terra na base das artes de lavoura.
		var x := 191 + 16 * i
		_vasos.append(_peca("Vaso%d" % i, p + Vector2(-6,-9), Rect2(x,16,12,9)))
		_peca("Boca%d" % i, p + Vector2(-5,-11), Rect2(x+1,14,10,2))
		_solos.append(_peca("Solo%d" % i, p + Vector2(-4,-11), Rect2(4,5,8,2), "terrain/solo_seco/uuuu"))
		plantas.append(_peca("Planta%d" % i, p, Rect2(), ""))
		_estados[i] = ""
	atualizar(sim, 0.0)

func _plantar(i: int, estado: String, cu: String) -> void:
	var planta := plantas[i]
	planta.visible = estado != "vazio" and D.CROPS.has(cu)
	var umido := estado in ["regado","brotou"]
	_solos[i].self_modulate = Color(0.47,0.52,0.62) if umido else Color.WHITE
	_vasos[i].self_modulate = Color(0.74,0.64,0.63) if umido else Color.WHITE
	if not planta.visible:
		planta.texture = null
		return
	var etapa := 2 if estado == "pronto" else (1 if estado == "brotou" else 0)
	var tex := Art.tex(D.arte_estagio(cu, [0,1,3][etapa]))
	planta.texture = tex
	var corte: int = ENTERRAR[cu][etapa]
	if estado == "seco":
		corte += 1
	var h := tex.get_height() - corte
	planta.region_enabled = true
	planta.region_rect = Rect2(0,0,tex.get_width(),h)
	planta.position = APOIOS[i] - Vector2(floorf(tex.get_width() * 0.5), 10+h)

func atualizar(sim: Object, dt: float) -> void:
	if not is_instance_valid(grupo) or sim.loc != "casa":
		return
	for i in 2:
		var estado := J.estado(sim,i)
		var cu := J.cultura(sim,i)
		if _estados[i] != estado or _culturas[i] != cu:
			_estados[i] = estado
			_culturas[i] = cu
			_plantar(i,estado,cu)
	var chuva: bool = sim.clima == "chuva"
	var tom := Color(0.65,0.72,0.81) if chuva else Color.WHITE
	if sim.clima == "nublado":
		tom = Color(0.87,0.89,0.91)
	var noite := smoothstep(1020.0,1200.0,float(sim.minute))
	tom = tom.lerp(Color(0.23,0.27,0.42),noite)
	_fase = fmod(_fase + dt, 24.0)
	for i in _vidros.size():
		_vidros[i].self_modulate = tom
		var gota := _gotas[i]
		gota.visible = chuva
		if chuva:
			var r: Rect2 = VIDROS[i]
			var passo := int(_fase * (5 + i) + 4*i)
			var y := passo % 12
			gota.visible = y + 2 <= r.size.y
			gota.position = r.position + Vector2(1+(floori(passo/12.0)*3+5*i)%7, y)
