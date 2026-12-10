extends SceneTree
## Tests on real own-project textures and the renderer's animation dispatch.
const A = preload("res://scripts/world/catalogo_animacoes.gd")
const W = preload("res://scripts/world/world_view.gd")
const S = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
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
	check(Art.faltando.is_empty(), "nenhuma textura ausente solicitada")
	w.free()
	print("ANIMACOES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("ANIMACOES_OK")
	quit(0 if falhas == 0 else 1)
