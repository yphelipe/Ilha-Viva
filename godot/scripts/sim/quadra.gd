extends RefCounted
## A extremidade livre de cada equipamento indica onde continuar o trabalho.
## Os gatilhos originais, as memórias e os encontros têm precedência.
const INDICACOES := {
	"vvaral":["mercearia","Lúcia","Balcão ao sul do varal"],
	"vrack":["teo","Teo","Casa no caminho do lago"],
	"vlenha2":["oficina","Bento","Encomendas na porta ao sul"],
	"vbanco2":["praca","Praça","Quadro a leste do poço"],
}

static func consultar(s:Object, c:Vector2i) -> Dictionary:
	var id:String=s.lay.objeto_em(c)
	if not INDICACOES.has(id):
		return {}
	var info:Array=INDICACOES[id]
	var destino:String=info[0]
	var estado:=""
	match destino:
		"mercearia","oficina":
			var sala:Dictionary=s.lay.sala_dados(destino)
			var aberto:bool=s.lay.sala_aberta(destino,s.minute)
			estado="%s · %02dh–%02dh"%["Aberto" if aberto else "Fechado",int(sala.abre)/60,int(sala.fecha)/60]
		"teo":
			estado="Teo está em casa" if not s.vizinhos.residente("teo").is_empty() else "Teo está fora"
			if s.vizinhos.presente("teo") and s.vizinhos.celula("teo")==Vector2i(65,9):
				estado="Teo pesca junto ao barco"
		"praca":
			estado="Consulte a agenda" if s.pedido_ativo().is_empty() else "Há um pedido em curso"
	return {"tipo":"ler","ok":true,"rotulo":"Guiar · "+info[1],
		"rota_quadra":destino,"texto":info[2]+" · "+estado}
