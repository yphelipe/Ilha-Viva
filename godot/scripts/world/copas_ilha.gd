extends RefCounted
const TIPOS = ["arvore","pinheiro","baoba","mangueira","tamarindo","acacia","ravenala","coqueiro","jacaranda","palmeira_rafia","bananeira","flamboyant","bambu","pandano","frangipani"]

static func chave(o:Dictionary, anterior:String)->String:
	if o.tipo not in TIPOS or o.id in ["bambu_v2","bambu_a1","mb_mangueira_037","tutor_leste"]:
		return anterior
	if o.tipo == "flamboyant":
		return "sprites/r21_copa_flamboyant_%d" % (String(o.id).sha256_text().left(6).hex_to_int()%3)
	return "sprites/r21_copa_%s_%d" % [o.tipo,String(o.id).hash()%3]
