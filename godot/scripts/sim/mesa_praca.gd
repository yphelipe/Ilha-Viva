extends RefCounted
## A cozinha da barraca serve os vizinhos. O prato não vai para a mochila.
const Voltas = preload("res://scripts/sim/voltas_estacao.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const D = preload("res://scripts/sim/defs.gd")
const R = preload("res://scripts/sim/receitas.gd")
const NOMES := {"lucia":"Lúcia","bento":"Bento","teo":"Teo"}
const MENU := {
	"lucia":["omelete","sopa_tomate","salada","omelete"],
	"bento":["ensopado","bolinho_bagre","ensopado","caldo_peixe"],
	"teo":["truta_ervas","molho_peixe","caldo_peixe","bolinho_bagre"]
}
const RECORDACOES := {
	"lucia":["Quando abri a venda, almoçava de pé. Hoje puxei uma cadeira.","O cheiro do tomate chegou antes da panela. Até fechei o caderno.","A flor da salada me lembrou o quintal da minha avó.","Guardei um lugar perto da janela. Amanhã, sente comigo."],
	"bento":["Meu pai dizia que o banco bom faz a sopa esfriar. Sente aqui.","Usei a tampa da caixa de pregos como bandeja. Lavei antes!","Na terceira colherada, achei o jeito de acertar aquele encaixe.","Fiz uma colher de madeira. O cabo cabe direitinho na sua mão."],
	"teo":["Eu costumava comer sozinho no barco. Hoje fiquei na praça.","Na minha casa a gente deixa o molho apurar até escurecer.","Lá na foz, eu reconheço a chuva pelo cheiro da água.","Levei um bolinho para o cais. Fiquei até as estrelas saírem."]
}
const SERVIDO := "mesa_prato_"
const LIDO := "mesa_prosa_"

static func temporada(dia: int) -> int:
	return (dia-1)/D.DIAS_ESTACAO

static func total(s: Object) -> int:
	var n := 0
	for id in MENU:
		var dia := int(s.prog.stats.get(SERVIDO+id,0))
		if dia > 0 and temporada(dia) == temporada(s.day):
			n += 1
	return n

static func validar(st: Dictionary, dia: int) -> bool:
	var datas := {}
	for k in st:
		if k.begins_with(SERVIDO) or k.begins_with(LIDO):
			var id: String = k.trim_prefix(SERVIDO).trim_prefix(LIDO)
			if not id in MENU or k not in [SERVIDO+id,LIDO+id]:
				return false
			var d := int(st[k])
			if d < 1 or d > dia:
				return false
			if k == LIDO+id:
				if d != int(st.get(SERVIDO+id,0)):
					return false
			else:
				if datas.has(d):
					return false
				datas[d] = true
	return true

static func motivo(s: Object, id: String) -> String:
	if not id in MENU or s.loc not in ["fazenda","cozinha_comunitaria"] or not s._pe_livre(s.pos) or s.contexto().tipo != "mesa_praca":
		return "Vá à barraca"
	if not s.feira_do_dia().is_empty():
		return "Hoje tem feira"
	if s.minute < 480 or s.minute >= 1080:
		return "Abre 8h–18h"
	var st: Dictionary = s.prog.stats
	var dia := int(st.get(SERVIDO+id,0))
	if dia > 0 and temporada(dia) == temporada(s.day):
		return "Já servido"
	for vizinho in MENU:
		if st.get(SERVIDO+vizinho,0) == s.day:
			return "Volte amanhã"
	if dia > 0 and not st.has(LIDO+id):
		return "Fale com "+NOMES[id]
	return ""

static func racoes(s: Object) -> int:
	return 7 if s.prog.stats.has(Voltas.MEDIDA) else 5

static func servir(s: Object, id: String) -> bool:
	if motivo(s,id) != "":
		return false
	var prato: String = MENU[id][s.estacao()]
	var ing: Dictionary = R.receita(prato).ing
	var premio := {"racao":racoes(s)} if total(s) == 2 else {}
	if not Tx.lotes(s,["inv"],[ing],[premio]).ok:
		return false
	Voltas.registrar(s,"servico")
	s.prog.stats[SERVIDO+id] = s.day
	s.prog.stats.erase(LIDO+id)
	s.ganha_xp("culinaria",5)
	s._ev("cozinhou_"+prato)
	return true

static func conversar(s: Object, id: String, fala: Dictionary) -> void:
	var st: Dictionary = s.prog.stats
	if not st.has(SERVIDO+id) or st.has(LIDO+id) or not s._perto_do_morador(id) or s.feira_aberta():
		return
	var dia := int(st[SERVIDO+id])
	st[LIDO+id] = dia
	var antes := int(s.vizinhos.amizades[id].pontos)
	s.vizinhos._ganha(id,25)
	fala.pontos += int(s.vizinhos.amizades[id].pontos)-antes
	fala.tier = s.vizinhos.tier(id)
	fala.texto = RECORDACOES[id][s.estacao(dia)]
	fala.mesa = true
