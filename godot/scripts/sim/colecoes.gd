extends RefCounted
## Caderno de descobertas: evidencias de acoes do jogador, nao posse de itens.
## Reaproveita as estatisticas persistidas do Progresso. Sem novo schema ou recompensa.
const Defs = preload("res://scripts/sim/defs.gd")
const GRUPOS := ["Fazenda", "Natureza", "Pesca", "Cozinha", "Ofícios"]
const DICAS := ["Colha culturas, ovos e leite.",
	"Colha flores e frutas e junte recursos no terreno.",
	"Fisgue os peixes na lagoa, respeitando o estoque.",
	"Prepare os pratos no fogão da sua casa.",
	"Fabrique insumos e recolha produtos das bancadas."]

static func entradas(grupo: int, stats: Dictionary) -> Array:
	var out: Array = []
	match grupo:
		0:
			for cid in Defs.CROPS.keys():
				_add(out, String(Defs.CROPS[cid].item), stats, ["colheu_" + String(cid), "colheu_estufa_" + String(cid)])
			_add(out, "ovo", stats, ["ovos"])
			_add(out, "leite", stats, ["coletou_leite"])
		1:
			_add(out, "flor", stats, ["colher_flor"])
			_add(out, "laranja", stats, ["colher_fruta"])
			for iid in ["aloe", "fibra_junco", "broto_samambaia"]:   # MM21: Mata dos Baobas
				_add(out, iid, stats, ["coletou_" + iid])
			_add(out, "madeira", stats, ["coletou_madeira"])
			_add(out, "pedra", stats, ["coletou_pedra"])
		2:
			for id in Defs.ITENS.keys():
				if Defs.ITENS[id].tipo == "peixe":
					_add(out, String(id), stats, ["pescou_" + String(id)])
		3, 4:
			for r in Defs.RECEITAS:
				var fabrica: bool = String(r.get("cat", "cozinhar")) == "fabricar"
				if (grupo == 4) == fabrica:
					_add(out, String(r.id), stats, [("fabricou_" if fabrica else "cozinhou_") + String(r.id)])
			if grupo == 4:
				for id in Defs.ITENS.keys():
					if Defs.ITENS[id].tipo == "processado":
						_add(out, String(id), stats, ["beneficiou_" + String(id)])
	return out

static func _add(out: Array, id: String, stats: Dictionary, chaves: Array) -> void:
	if not Defs.ITENS.has(id):
		return
	var visto: bool = false
	for k in chaves:
		if int(stats.get(k, 0)) > 0:
			visto = true
	out.append({"id": id, "nome": String(Defs.ITENS[id].nome), "visto": visto})

static func progresso(stats: Dictionary, grupo: int = -1) -> Vector2i:
	var total := Vector2i.ZERO
	for g in range(GRUPOS.size()):
		if grupo >= 0 and g != grupo:
			continue
		for e in entradas(g, stats):
			total.y += 1
			if e.visto:
				total.x += 1
	return total

static func descoberto(stats: Dictionary, id: String) -> bool:
	for g in range(GRUPOS.size()):
		for e in entradas(g, stats):
			if e.id == id:
				return bool(e.visto)
	return false
