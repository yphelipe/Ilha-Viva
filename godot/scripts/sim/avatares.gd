extends RefCounted
## Seleção por rig próprio; nenhum NPC, placeholder ou avatar do outro sexo como substituto.
const A = preload("res://scripts/world/catalogo_animacoes.gd")
const PADRAO := "feminino"
const RIGS := {"feminino": "fazendeira_b", "masculino": "fazendeiro_b"}
const ACOES := ["hoe", "water", "harvest", "chop", "mine", "scythe"]
const DIRECOES := ["north", "south", "east", "west"]

static func rig(id: String) -> String:
	return String(RIGS.get(id, ""))

static func disponivel(id: String) -> bool:
	var chave: String = rig(id)
	if chave == "":
		return false
	var dados: Dictionary = A.ator(chave)
	if dados.is_empty() or String(dados.get("familia", "")) != "characters" or String(dados.get("lado_base", "")) != "":
		return false
	for dir in DIRECOES:
		if String(dados.get("idle", {}).get(dir, "")) == "" or A.quadros(chave, "walk", dir).size() < 4:
			return false
		for acao in ACOES:
			if A.quadros(chave, acao, dir).size() < 4:
				return false
	return true

static func previa(id: String) -> Texture2D:
	return A.repouso(rig(id), "south") if disponivel(id) else null
