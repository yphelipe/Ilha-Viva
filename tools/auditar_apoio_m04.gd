extends SceneTree
## M04 | Pés apoiados em TODOS os quadros de TODOS os atores do catálogo (avatares, moradores, animais animados).
## Mede, sem renderer, a última linha de pixel não transparente de cada quadro e compara com a base de caminhada do mesmo ator
## e direção (a mesma regra que o jogo usa para posicionar o sprite: tools/apoio_solo.gd). Falha quando a base de um quadro de
## CAMINHADA/REPOUSO difere mais que TOL_PE px da mediana do clipe (pé flutuando ou afundando ao andar). Em ações com
## ferramenta a base pode descer sob o pé (cabo, lâmina), então só é relatada, não reprovada, salvo desvio > TOL_ACAO.
## godot --headless --path godot -s /home/user/novo-rpg/tools/auditar_apoio_m04.gd   (AUDITORIA_OUT=<json> opcional)
const A = preload("res://scripts/world/catalogo_animacoes.gd")
const Art = preload("res://scripts/art.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const TOL_PE := 2
const TOL_ACAO := 8
var falhas := 0
var quadros_total := 0
var linhas: Array = []

func _init() -> void:
	call_deferred("rodar")

func mediana(v: Array) -> int:
	var c: Array = v.duplicate()
	c.sort()
	return int(c[c.size() / 2]) if not c.is_empty() else 0

func rodar() -> void:
	var atores: Dictionary = A.dados()
	var ids: Array = atores.keys()
	ids.sort()
	for id in ids:
		var ator: Dictionary = atores[id]
		var clips: Dictionary = ator.get("clips", {})
		for nome in clips.keys():
			var c: Dictionary = clips[nome]
			for dir in c.get("direcoes", {}).keys():
				var fs: Array = c.direcoes[dir]
				var bases: Array = []
				var alturas: Array = []
				for k in fs:
					var tx: Texture2D = Art.tex(String(k))
					if tx == null:
						continue
					bases.append(tx.get_height() - Apoio.linha(tx))     # folga entre o pé e o fundo da textura
					alturas.append(tx.get_height())
					quadros_total += 1
				if bases.is_empty():
					continue
				var med: int = mediana(bases)
				var maior: int = 0
				for b in bases:
					maior = maxi(maior, absi(int(b) - med))
				var acao: bool = String(nome).begins_with("hoe") or String(nome).begins_with("water") or String(nome).begins_with("harvest") \
					or String(nome).begins_with("chop") or String(nome).begins_with("mine") or String(nome).begins_with("scythe") or String(nome).begins_with("fish")
				var tol: int = TOL_ACAO if acao else TOL_PE
				var ok: bool = maior <= tol
				if not ok:
					falhas += 1
				linhas.append({"ator": id, "clip": nome, "dir": dir, "quadros": bases.size(), "folga_mediana": med, "maior_desvio": maior, "acao": acao, "ok": ok})
				if not ok:
					print("PE_DESVIO ", id, " ", nome, " ", dir, " quadros=", bases.size(), " folga_mediana=", med, " maior_desvio=", maior, " tol=", tol)
	var piores: Array = linhas.duplicate()
	piores.sort_custom(func(a, b): return int(a.maior_desvio) > int(b.maior_desvio))
	print("APOIO_ATORES ", atores.size(), " clipes_dir=", linhas.size(), " quadros=", quadros_total, " falhas=", falhas)
	for i in mini(8, piores.size()):
		print("  pior ", piores[i].ator, " ", piores[i].clip, " ", piores[i].dir, " desvio=", piores[i].maior_desvio, " acao=", piores[i].acao)
	var out := OS.get_environment("AUDITORIA_OUT")
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify({"quadros": quadros_total, "falhas": falhas, "linhas": linhas}, "\t"))
		f.close()
	print("APOIO_ATORES_OK" if falhas == 0 else "APOIO_ATORES_FALHA")
	quit(1 if falhas > 0 else 0)
