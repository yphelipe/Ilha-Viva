extends CanvasLayer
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
