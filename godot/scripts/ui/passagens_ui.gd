extends RefCounted
const Piso = preload("res://scripts/sim/passagens_roca.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Art = preload("res://scripts/art.gd")
const D = preload("res://scripts/sim/defs.gd")
const PASSO := 26
const ORIGEM := Vector2(0, 24)
const OURO := Color(1, 0.87, 0.52)

static func abrir(m: Object) -> void:
	var p: Control = m.corpo
	var f: Font = m.fonte
	Estilo.rotulo(p, f, Vector2(0, 2), "Caminhos da roça", OURO)
	Estilo.rotulo(p, f, Vector2(174, 2), "Casa ao norte")
	Estilo.botao(p, f, Vector2(272, 0), Vector2(140, 19), "Voltar a Planejar", func(): m._ir("planejar"), false, true).name = "voltar_caminhos"
	for y in Piso.LINHAS:
		for x in Piso.COLUNAS:
			var c := Piso.AREA.position + Vector2i(x, y)
			var b := Estilo.botao(p, f, ORIGEM + Vector2(x, y) * PASSO, Vector2(25, 25), "", func(): _tocar(m, c), false)
			b.name = _nome(c)
			var figura := TextureRect.new()
			figura.name = "Piso"
			figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
			figura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			figura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			figura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			figura.position = Vector2(1,1)
			figura.size = Vector2(23,23)
			b.add_child(figura)
	Estilo.rotulo(p, f, Vector2(273, 28), "Desenhos prontos", OURO)
	for i in Piso.NOMES.size():
		var idx := i
		Estilo.botao(p, f, Vector2(272, 44 + i * 27), Vector2(140, 24), Piso.NOMES[i], func(): _modelo(m, idx), false).name = "padrao_" + str(idx)
	Estilo.rotulo(p, f, Vector2(273, 131), "A enxada tira a pedra")
	Estilo.rotulo(p, f, Vector2(273, 143), "só onde você cavar.")
	Estilo.rotulo(p, f, Vector2(273, 161), "O plantio fica protegido.", OURO)
	Estilo.rotulo(p, f, Vector2(0, 186), "Toque na terra para pôr uma pedra ou na pedra para tirar.")
	_atualizar(m)

static func _nome(c: Vector2i) -> String:
	return "piso_%d_%d" % [c.x, c.y]

static func _modelo(m: Object, i: int) -> void:
	if Piso.aplicar(m.sim, i):
		m.caminhos_alterados = true
		_atualizar(m)

static func _tocar(m: Object, c: Vector2i) -> void:
	if Piso.alternar(m.sim, c):
		m.caminhos_alterados = true
		_atualizar(m)

static func _atualizar(m: Object) -> void:
	var linhas := Piso.ler(m.sim)
	var total := 0
	for y in Piso.LINHAS:
		for x in Piso.COLUNAS:
			var c := Piso.AREA.position + Vector2i(x, y)
			var b: Button = m.corpo.get_node(_nome(c))
			var icone: TextureRect = b.get_node("Piso")
			var pedra := (int(linhas[y]) & (1 << x)) != 0
			var tex := "terrain/praca_f1/uuuu" if pedra else "terrain/grass_dirt/uuuu"
			b.disabled = not Piso.livre(m.sim, c)
			var texto := "Retirar pedra" if pedra else "Pôr pedra"
			if b.disabled:
				var st: Dictionary = m.sim.soil.get(c, {})
				var cu: String = st.get("cultura", "")
				if D.CROPS.has(cu):
					tex = D.arte_estagio(cu, D.estagio_visual(int(st.idade), int(D.CROPS[cu].dias)))
					texto = D.CROPS[cu].nome
				else:
					tex = "terrain/solo_molhado/uuuu" if st.get("molhado", false) else "terrain/solo_seco/uuuu"
					texto = "Terra preparada"
			if pedra:
				total += 1
			b.tooltip_text = "%s · %d, %d" % [texto, x+1, y+1]
			icone.texture = Art.tex(tex)
	var pos: Vector2i = m.sim.celula() - Piso.AREA.position
	var onde := "Fora da roça"
	if m.sim.loc == "fazenda" and Piso.AREA.has_point(m.sim.celula()):
		onde = "Você · coluna %d, linha %d" % [pos.x+1,pos.y+1]
		m.corpo.get_node(_nome(m.sim.celula())).self_modulate = OURO
	m.status.text = "%d pedras  ·  60 espaços  ·  %s" % [total,onde]
