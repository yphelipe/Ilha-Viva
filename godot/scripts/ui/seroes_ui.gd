extends RefCounted
## Dois grupos de quatro lembranças. Cada botão usa o mesmo ícone nativo
## da mochila. O bilhete pode ser lido também com a música desativada.
const Estilo = preload("res://scripts/ui/estilo.gd")
const Itens = preload("res://scripts/ui/itens_ui.gd")
const S = preload("res://scripts/sim/seroes.gd")
const FICHAS := {
	"roca":["Roça","regador"], "aves":["Aves","ovo"],
	"pesca":["Pesca","truta"], "cozinha":["Cozinha","omelete"],
	"pomar":["Pomar","laranja"], "vila":["Vila","flor"],
	"viveiro":["Viveiro","nabo"], "mares":["Marés","caldo_peixe"]
}
const OURO := Color("ffdf90")
const VERDE := Color("baf0c5")
const PALHA := Color("d6c3a3")

static func abrir(m: CanvasLayer) -> void:
	var corpo: Control = m.corpo
	var fonte: Font = m.fonte
	var n := S.total(m.sim)
	if not S.CAPITULOS.has(m._serao):
		m._serao = "roca"
		for id in S.CAPITULOS:
			if S.liberado(m.sim,id):
				m._serao = id
				break
	Estilo.rotulo(corpo,fonte,Vector2(0,4),"Serões da ilha · %d/%d canções" % [n,S.CAPITULOS.size()],OURO)
	Estilo.botao(corpo,fonte,Vector2(316,0),Vector2(98,21),"Descobertas",m._ir.bind("colecoes"),false).name = "seroes_voltar"
	var i := 0
	for id in S.CAPITULOS:
		var aberta := S.liberado(m.sim,id)
		var pos := Vector2(2 + 51*(i%4),31 + 70*(i/4))
		var b := Estilo.slot(corpo,fonte,pos,Vector2(46,46),"serao_"+id,m._escolher_serao.bind(id))
		var imagem := Itens.icone(FICHAS[id][1])
		b.mostrar({"icone":imagem,"sel":id==m._serao,"vazio":not aberta,"tecla":"" if aberta else "?"})
		var legenda := Estilo.rotulo(corpo,fonte,pos+Vector2(0,46),FICHAS[id][0],VERDE if aberta else PALHA)
		legenda.size.x = 46
		legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		i += 1
	var atual: String = m._serao
	var f: Dictionary = S.CAPITULOS[atual]
	var feita := S.liberado(m.sim,atual)
	Estilo.rotulo(corpo,fonte,Vector2(217,36),f.titulo,OURO)
	Estilo.rotulo(corpo,fonte,Vector2(217,56),"Bilhete de "+f.autor if feita else "Como liberar",VERDE)
	var nota := Estilo.rotulo(corpo,fonte,Vector2(217,77),"")
	nota.name = "serao_texto"
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.size = Vector2(192,83)
	nota.text = f.bilhete if feita else f.pista
	Estilo.rotulo(corpo,fonte,Vector2(2,180),"Álbum completo!" if n==S.CAPITULOS.size() else "?   Toque no ícone para ver a pista.",PALHA)
	if feita:
		var tocando: bool = m._tocando_cancao=="serao_"+atual
		var botao := Estilo.botao(corpo,fonte,Vector2(217,171),Vector2(192,28),"Parar" if tocando else "Ouvir",m._tocar_serao.bind(atual),false)
		botao.name = "serao_ouvir"
		if float(m.cfg.get("vol_musica",0.8))<=0.001:
			m.status.text = "Música sem som. Ajuste o volume em Opções."
	else:
		Estilo.rotulo(corpo,fonte,Vector2(217,180),"Bilhete e canção por descobrir",PALHA)
