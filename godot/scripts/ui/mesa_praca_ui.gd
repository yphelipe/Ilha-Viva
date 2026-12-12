extends CanvasLayer
const C = preload("res://scripts/sim/caderno.gd")
const Mesa = preload("res://scripts/sim/mesa_praca.gd")
const R = preload("res://scripts/sim/receitas.gd")
const D = preload("res://scripts/sim/defs.gd")
const E = preload("res://scripts/ui/estilo.gd")
const Animacoes = preload("res://scripts/world/catalogo_animacoes.gd")
const Itens = preload("res://scripts/ui/itens_ui.gd")
const OURO := Color(1,0.86,0.45)
signal fechado
var sim: Object
var fonte: Font
var painel: NinePatchRect
var caderno := false
var escolha := ""
var mensagem := ""

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	E.fundo(self)
	desenhar()
	E.entrada(painel)

func desenhar() -> void:
	if painel:
		remove_child(painel)
		painel.queue_free()
	var tam := Vector2(446,242)
	painel = E.painel(self,((get_viewport().get_visible_rect().size-tam)/2).round(),tam)
	E.rotulo(painel,fonte,Vector2(15,10),"Cozinha da praça   ·   "+sim.data_texto(),OURO)
	E.rotulo(painel,fonte,Vector2(15,25),"Um prato por dia, das 8h às 18h. A barraca fecha para a feira.")
	E.botao(painel,fonte,Vector2(364,9),Vector2(68,21),"Fechar",fechar_menu,false).name = "fechar"
	if not sim.carreira.is_empty():
		E.botao(painel,fonte,Vector2(277,9),Vector2(80,21),"Pratos" if caderno else "Caderno",_alternar,false).name = "caderno"
		if caderno:
			_paginas()
			return
	var x := 13
	for id in Mesa.MENU:
		var prato: String = Mesa.MENU[id][sim.estacao()]
		var motivo := Mesa.motivo(sim,id)
		var cartao := E.painel(painel,Vector2(x,41),Vector2(134,119))
		var pessoa := TextureRect.new()
		pessoa.texture = Animacoes.por_tempo(id,"","baixo",0)
		pessoa.position = (Vector2(37,30)-pessoa.texture.get_size()/2).round()
		cartao.add_child(pessoa)
		var icone := TextureRect.new()
		icone.texture = Itens.icone(prato)
		icone.position = Vector2(77,14)
		cartao.add_child(icone)
		E.rotulo(cartao,fonte,Vector2(12,49),Mesa.NOMES[id],OURO)
		E.rotulo(cartao,fonte,Vector2(12,62),D.ITENS[prato].nome)
		var y := 120
		for k in R.receita(prato).ing:
			var n := int(R.receita(prato).ing[k])
			var tem := int(sim.inv.get(k,0))
			E.rotulo(painel,fonte,Vector2(x+12,y),"%s  %d/%d" % [D.ITENS[k].nome,tem,n],Color(0.8,1,0.63) if tem >= n else Color(1,0.69,0.55))
			if tem < n and motivo == "":
				motivo = "Falta ingrediente"
			y += 13
		var texto := motivo if motivo != "" else ("Confirmar" if escolha == id else "Preparar")
		var botao := E.botao(painel,fonte,Vector2(x,166),Vector2(134,24),texto,preparar.bind(id),false)
		botao.name = "prato_"+id
		botao.disabled = motivo != ""
		x += 143
	var n := Mesa.total(sim)
	E.rotulo(painel,fonte,Vector2(16,198),"Nesta estação   %d/3   ·   Sirva os três vizinhos para ganhar %d rações." % [n,Mesa.racoes(sim)],OURO)
	E.rotulo(painel,fonte,Vector2(16,215),mensagem if mensagem != "" else "A refeição é do vizinho. Converse depois para ganhar até 25 de amizade.")

func preparar(id: String) -> void:
	if escolha != id:
		escolha = id
		mensagem = "Usar os ingredientes da mochila para servir "+Mesa.NOMES[id]+"? Toque em Confirmar."
	else:
		escolha = ""
		if Mesa.servir(sim,id):
			mensagem = "Prato servido! Converse com "+Mesa.NOMES[id]+"." + (" Você ganhou %d rações." % Mesa.racoes(sim) if Mesa.total(sim)==3 else "")
		else:
			mensagem = "Confira o horário, os ingredientes e o espaço na mochila."
	desenhar()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()

func _alternar() -> void:
	caderno = not caderno
	escolha = ""
	mensagem = ""
	desenhar()

func _paginas() -> void:
	var st: Dictionary = sim.prog.stats
	var n := C.total(st)
	E.rotulo(painel,fonte,Vector2(16,46),"Receitas de família    ·    %d de 3 páginas" % n,OURO)
	var x := 14
	for id in C.PAGINAS:
		var info: Array = C.PAGINAS[id]
		var pronta := st.has("caderno_"+id)
		var cartao := E.painel(painel,Vector2(x,63),Vector2(134,90))
		var pessoa := TextureRect.new()
		pessoa.texture = Animacoes.por_tempo(id,"","baixo",0)
		pessoa.position = (Vector2(28,26)-pessoa.texture.get_size()/2).round()
		cartao.add_child(pessoa)
		E.rotulo(cartao,fonte,Vector2(54,17),Mesa.NOMES[id],OURO)
		E.rotulo(cartao,fonte,Vector2(54,30),"Aprendi" if pronta else D.ITENS[info[0]].nome+" ×1")
		E.rotulo(cartao,fonte,Vector2(10,52),info[2])
		E.rotulo(cartao,fonte,Vector2(10,67),"Fogão · Técnicas" if pronta else {"lucia":"Mercearia","bento":"Oficina","teo":"Casa ou cais"}[id],Color(0.8,1,0.7))
		x += 142
	var dica := "Reserve três madeiras para a capa. Depois, use o torno da oficina."
	if not st.has(C.INICIO):
		_acao("capa","Reservar 3 madeiras (%d)" % sim.inv.get("madeira",0),16)
	elif not st.has(C.CAPA):
		dica = "Bento guardou sua madeira. Use o torno à esquerda da oficina aberta."
	elif n < 3:
		dica = "Converse com cada vizinho e escolha Receita de família. Sem prazo."
	elif not st.has(C.FIM):
		dica = "A vila guardou uma cópia! Escolha uma ajuda para a fazenda."
		_acao("horta","Horta · 3 adubos",16)
		_acao("aves","Animais · 12 rações",226)
	else:
		dica = "Caderno partilhado. As três receitas estão em Técnicas no fogão."
	E.rotulo(painel,fonte,Vector2(16,160),dica,OURO)
	E.rotulo(painel,fonte,Vector2(16,215),mensagem)

func _acao(id: String, rotulo: String, x: int) -> void:
	var b := E.botao(painel,fonte,Vector2(x,180),Vector2(192,24),"Confirmar" if escolha == id else rotulo,_confirmar.bind(id),false)
	b.name = "projeto_"+id
	b.disabled = not C.balcao(sim) or (id == "capa" and sim.inv.get("madeira",0) < 3)

func _confirmar(id: String) -> void:
	if escolha != id:
		escolha = id
		mensagem = "Toque em Confirmar para reservar a madeira." if id == "capa" else "Escolha única. Toque em Confirmar para receber."
	else:
		escolha = ""
		var ok := C.encadernar(sim) if id == "capa" else C.partilhar(sim,id == "horta")
		mensagem = "Madeira reservada." if id == "capa" else "Ajuda recebida na mochila."
		if not ok:
			mensagem = "Confira o horário, os materiais e o espaço na mochila."
	desenhar()
