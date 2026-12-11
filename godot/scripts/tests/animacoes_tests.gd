extends SceneTree
## Tests on real own-project textures and the renderer's animation dispatch.
const A = preload("res://scripts/world/catalogo_animacoes.gd")
const W = preload("res://scripts/world/world_view.gd")
const S = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var falhas: int = 0
var checks: int = 0

func check(v: bool, msg: String) -> void:
	checks += 1
	if not v:
		falhas += 1
		print("FALHA: ", msg)

func _init() -> void:
	check(A.dados().size() >= 5, "cinco atores conhecidos")
	var b: Array = A.quadros("bento", "walk", "south")
	check(b.size() == 6 and String(b[0]).ends_with("south_01"), "Bento sul: primeiro quadro real 01, seis quadros")
	check(A.espelha("bento", "dir") and not A.espelha("bento", "esq"), "Bento mantém base west")
	check(A.espelha("lucia", "esq") and not A.espelha("lucia", "dir"), "Lúcia mantém base east")
	var w: W = W.new()
	w.sim = S.new()
	var bi: Texture2D = A.repouso("bento", "south")
	var b1: Texture2D = w._tex_morador("bento", "walk", "baixo", 0.0)
	var b2: Texture2D = w._tex_morador("bento", "walk", "baixo", 0.12)
	check(bi != null and b1 != null and b2 != null and b1 != bi and b1 != b2, "Bento realmente alterna quadros ao caminhar")
	check(w._tex_morador("bento", "walk", "baixo", 0.61) == b1, "loop de caminhada volta ao quadro inicial")
	check(w._tex_morador("bento", "", "baixo", 2.0) == bi, "repouso não usa quadro de caminhada")
	for dir in ["baixo", "cima", "esq", "dir"]:
		w.sim.facing = dir
		for estado in ["hoe", "water", "harvest", "chop", "mine", "scythe"]:
			var fs: Array = A.quadros("fazendeira_b", estado, dir)
			var fm: Array = A.quadros("fazendeiro_b", estado, dir)
			check(fm.size() == fs.size() and String(fm[0]).contains("fazendeiro_b/anim_" + estado + "_v2/"), "rig masculino: mesmas acoes e quadros: " + estado + "/" + dir)
			check(fs.size() == 9 and String(fs[0]).contains("_v2/"), "ação prioriza versão nova: " + estado + "/" + dir)
			var t: float = w.tocar_acao(estado)
			check(is_equal_approx(t, 9.0 / 14.0) and w.acao_ativa(), "duração compartilhada: " + estado + "/" + dir)
			var ultimo: Texture2D = w._tex_jogador(estado, dir, t + 10.0)
			check(ultimo != null and ultimo == Art.tex(String(fs.back())), "ação não repete nem corta último quadro")
	for dr in ["north", "south", "east", "west"]:
		var fs: Array = A.quadros("zebu_f1", "walk", dr)
		check(fs.size() == 8 and A.clip("zebu_f1", "walk", dr).modo == "distancia", "zebu preserva 8 quadros ligados à distância")
		check(A.por_indice("zebu_f1", "walk", dr, 7) == Art.tex(String(fs.back())), "seleção por distância preservada")
		check(A.por_indice("zebu_f1", "walk", dr, -1) == A.repouso("zebu_f1", dr), "zebu parado em repouso")
	check(A.por_tempo("bento", "acao_inexistente", "baixo", 1.0) == bi, "fallback para repouso do próprio ator")
	check(A.por_tempo("nao_existe", "walk", "baixo", 0.0) == null, "sem personagem substituto")
	check(Avatares.disponivel("feminino"), "rig feminino completo")
	var legado: Dictionary = w.sim.para_dict()
	check(not legado.has("avatar") and S.validar(legado) == "", "save feminino legado permanece compatível")
	var ruim: Dictionary = legado.duplicate(true)
	ruim.versao = Defs.SAVE_VERSION_AVATAR
	ruim.avatar = "teo"
	check(S.validar(ruim) != "", "NPC nao vira avatar")
	check(Avatares.disponivel("masculino"), "rig masculino completo (idle, walk e seis acoes em quatro direcoes)")
	check(Avatares.previa("masculino") != null and Avatares.previa("masculino") != Avatares.previa("feminino"), "previa masculina propria, distinta da feminina")
	if Avatares.disponivel("masculino"):
		w.sim.avatar = "masculino"
		for dir2 in ["baixo", "cima", "esq", "dir"]:
			w.sim.facing = dir2
			for estado2 in ["hoe", "water", "harvest", "chop", "mine", "scythe"]:
				var t2: float = w.tocar_acao(estado2)
				var ult2: Texture2D = w._tex_jogador(estado2, dir2, t2 + 10.0)
				var fm2: Array = A.quadros("fazendeiro_b", estado2, dir2)
				check(ult2 != null and ult2 == Art.tex(String(fm2.back())), "avatar masculino usa o proprio rig na acao: " + estado2 + "/" + dir2)
		var novo: Dictionary = w.sim.para_dict()
		var carregado = S.new()
		check(novo.versao == Defs.SAVE_VERSION_AVATAR and carregado.de_dict(novo) == "" and carregado.avatar == "masculino", "avatar masculino persiste no v13")
		w.sim.avatar = "feminino"
	else:
		ruim.avatar = "masculino"
		check(S.validar(ruim) != "", "save com rig ainda ausente recusado sem perder dados")
	# Todos os quadros de repouso/caminhada: o ultimo pixel visivel coincide com o apoio.
	for id in A.dados():
		var a: Dictionary = A.ator(id)
		var ids: Array = a.idle.values()
		for frames in a.clips.walk.direcoes.values():
			ids.append_array(frames)
		for key in ids:
			var tx: Texture2D = Art.tex(String(key))
			var im: Image = tx.get_image()
			if im.is_compressed():
				im.decompress()
			var ultimo: int = -1
			for y in range(im.get_height()):
				for x in range(im.get_width()):
					if im.get_pixel(x, y).a > 0.1:
						ultimo = y
			var off: Vector2 = Apoio.deslocamento(tx)
			check(ultimo >= 0 and is_equal_approx(off.y + float(ultimo) + 1.0, 0.0), "contato no solo: " + String(key))
			if id != "fazendeira_b" and id != "zebu_f1":
				check(w._ancora_propria(tx, false) == w._ancora_propria(tx, true), "sem elevar NPC ao andar: " + String(key))
	check(Art.faltando.is_empty(), "nenhuma textura ausente solicitada")
	w.free()
	print("ANIMACOES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("ANIMACOES_OK")
	quit(0 if falhas == 0 else 1)
