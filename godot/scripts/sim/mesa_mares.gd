extends RefCounted
## Cozinha de campo. A encomenda usa a mochila local sem puxar mantimentos
## da casa. Consumir primeiro o peixe de menor venda base e mostrar qual.
const Estoque = preload("res://scripts/sim/estoque_tx.gd")

static func peixe(s:Object) -> String:
	for id in ["bagre","carpa","truta"]:
		if int(s.inv.get(id,0))>0:
			return id
	return ""

static func cozinhar(s:Object) -> Dictionary:
	if s.loc!="fazenda" or s.alvo()!=s.Mares.MESA or s.tool_name()!="mao" or not s._pe_livre(s.pos):
		return {"ok":false,"motivo":"longe_do_fogao"}
	if s.Mares.estado(s)!="cozinha":
		return {"ok":false,"motivo":"nada_aqui"}
	var id:=peixe(s)
	if id=="" or int(s.inv.get("ovo",0))<1:
		return {"ok":false,"motivo":"sem_ingredientes"}
	var tx:=Estoque.lotes(s,["inv"],[{id:1,"ovo":1}],[{"caldo_peixe":1}])
	if not tx.ok:
		return tx
	s.ganha_xp("culinaria",5)
	s._ev("cozinhou_caldo_peixe")
	return {"ok":true,"saida":"caldo_peixe","peixe":id,"qtd":1}
