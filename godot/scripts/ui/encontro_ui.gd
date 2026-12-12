extends CanvasLayer
## Conversa curta no cenário, com confirmação separada para compromissos.
const E = preload("res://scripts/ui/estilo.gd")
const L = preload("res://scripts/sim/encontros.gd")
const R = preload("res://scripts/ui/retratos.gd")
const I = preload("res://scripts/ui/itens_ui.gd")
const D = preload("res://scripts/sim/defs.gd")
const OURO := Color(1,0.86,0.45)
signal fechado
signal mudou(som: String)
var sim: Object
var fonte: Font
var painel: NinePatchRect
var pendente := ""
var resposta := ""
var banco := false

var camera: Camera2D
var origem: Vector2
var movimento: Tween

func abrir(s: Object, f: Font, vista: Camera2D = null) -> void:
	sim = s
	fonte = f
	layer = 20
	banco = L.local(s)==L.BANCO
	# O painel cobre a parte inferior. Enquadre os pés e o interlocutor acima dele.
	if vista:
		camera = vista
		origem = camera.position
		var alvo := origem + Vector2(0,48)
		if banco and L.disponivel(s):
			alvo.x = roundf((s.pos.x+s.vizinhos.estado.teo.pos.x)/2)
		movimento = create_tween().set_trans(Tween.TRANS_SINE)
		movimento.tween_method(_enquadrar,origem,alvo,0.32)
	desenhar()
	E.entrada(painel)

func botao(id: String, texto: String, x: int, acao: Callable) -> Button:
	var b := E.botao(painel,fonte,Vector2(x,105),Vector2(132,24),texto,acao,false)
	b.name = id
	return b

func desenhar() -> void:
	if painel:
		remove_child(painel)
		painel.queue_free()
	var tam := Vector2(432,140)
	var tela := get_viewport().get_visible_rect().size
	painel = E.painel(self,Vector2((tela.x-tam.x)/2,tela.y-tam.y-6).round(),tam)
	var st: Dictionary = sim.prog.stats
	var n := L.etapa(st)
	var sem := L.semente(sim)
	var ic := TextureRect.new()
	ic.texture = R.textura("teo") if banco else I.icone("semente_"+sem)
	if ic.texture:
		ic.position = (Vector2(49,53)-ic.texture.get_size()/2).round()
		painel.add_child(ic)
	var titulo: String = "Teo   ·   "+L.TITULOS[n] if banco else "Soa   ·   Casa das sementes"
	E.rotulo(painel,fonte,Vector2(91,12),titulo,OURO)
	var fala := E.rotulo(painel,fonte,Vector2(91,30),"")
	fala.name = "fala"
	fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fala.size = Vector2(320,50)
	fala.add_theme_font_size_override("font_size",10)
	var dica := ""
	botao("sair","Voltar",287,fechar_menu)
	if not resposta.is_empty():
		fala.text = resposta
	elif banco:
		dica = "%d de amizade" % sim.vizinhos.amizades.teo.pontos
		if not L.disponivel(sim):
			fala.text = "Um risco na madeira marca onde Teo se senta. Procure-o aqui no almoço, em dia seco e sem feira."
			dica += "   ·   Espere Teo chegar à praça."
		elif pendente!="":
			fala.text = {"sentar":"Posso contar por que escolho sempre este banco?",
				"namorar":"Quero sair com você. Gostaria de começar um namoro comigo?",
				"noivar":"Uma flor para Teo. Quer pedir a mão dele? Os votos poderão acontecer em sete dias.",
				"casar":"Quero partilhar a casa e a vida com você. Quer trocar votos aqui, onde tudo começou?",
				"amizade":"Quer encerrar a relação e os acordos da casa? A amizade e as lembranças da praça ficam."}[pendente]
			botao("confirmar","Confirmar",12,_aplicar.bind(pendente))
			botao("cancelar","Agora não",149,_perguntar.bind(""))
		else:
			fala.text = ["A sombra fica boa aqui perto da água. Senta um pouco?",
				"Trouxe uma linha a mais. Gosto das nossas conversas. Quer continuar como amigos ou tentar algo novo?",
				"Guardei a primeira concha que encontramos. Um dia vou fazer um par de alianças.",
				"Escolhi este banco para os nossos votos. Quero ouvir a praça inteira batendo palmas.",
				"Hoje saí de casa bem cedo. Ainda sobrou um pouco do sol da manhã para nós."][n]
			if L.proximo(sim)!="":
				dica += "   ·   " + L.proximo(sim)
			if n<4 and L.proximo(sim)=="":
				botao("escolher",["Sentar com Teo","Namorar","Pedir · 1 flor","Trocar votos"][n],12,_perguntar.bind(L.ESCOLHAS[n]))
			elif st.get(L.DIA,0)!=sim.day:
				botao("almoco","Dividir 1 laranja",12,_aplicar.bind("almoco")).disabled = sim.inv.get("laranja",0)<1
			if n==1 and L.proximo(sim)=="" and sim.inv.get("laranja",0)>0:
				botao("almoco","Dividir 1 laranja",149,_aplicar.bind("almoco"))
			if n>=2:
				botao("amizade","Sermos amigos",149,_perguntar.bind("amizade"))
	else:
		var qtd := 4 if st.has(L.ABRIGO) else 2
		var espera := maxi(0,7+int(st.get(L.TROCA,-7))-int(sim.day))
		fala.text = "Deixe uma flor. Separei %d sementes de %s. %s" % [qtd,D.CROPS[sem].nome.to_lower(),"Guarde até a primavera." if sim.estacao()==3 else "Confira o prazo em Planejar."]
		dica = "Troca em %d dia(s)." % espera if espera>0 else "Uma troca por semana."
		botao("troca","Trocar 1 flor",12,_trocar.bind(sem)).disabled = espera>0
		if not st.has(L.ABRIGO):
			dica += " Após a primeira troca e a lição de Ria, faça um abrigo."
			botao("abrigo","Abrigo · 3 mad. 2 ped.",149,_instalar).disabled = not st.has(L.PRIMEIRA) or not st.has(L.Campo.ROTACAO)
		else:
			var espera_ave := L.escuta(sim)
			dica += " "+(espera_ave if espera_ave!="" else "Há um canto entre os ramos. Observe sem se aproximar.")
			botao("escutar","Ouvir o fody",149,_escutar).disabled = espera_ave!=""
	E.rotulo(painel,fonte,Vector2(14,85),dica,OURO)

func _perguntar(id: String) -> void:
	pendente = id
	desenhar()

func _aplicar(id: String) -> void:
	if resposta!="":
		return
	_finalizar(L.conversar(sim,id))

func _trocar(sem: String) -> void:
	if resposta!="":
		return
	_finalizar("A flor ficou entre as páginas do herbário. As sementes estão na sua mochila." if L.trocar(sim,sem) else "")

func _instalar() -> void:
	if resposta!="":
		return
	_finalizar("O abrigo protege as sementes da umidade. As próximas trocas rendem o dobro!" if L.instalar(sim) else "")

func _escutar() -> void:
	if resposta!="":
		return
	_finalizar("Um fody salta entre as hastes e abre uma semente com o bico. Você anota o canto para Ria." if L.observar(sim) else "","passaro_1")

func _finalizar(texto: String, som: String = "fala") -> void:
	if resposta!="":
		return
	resposta = texto if texto!="" else "Não foi possível concluir. Confira os materiais, a mochila e o local."
	if texto!="":
		mudou.emit(som)
	desenhar()

func _enquadrar(pos: Vector2) -> void:
	if is_instance_valid(camera):
		camera.position = pos.round()

func _restaurar() -> void:
	if movimento and movimento.is_valid():
		movimento.kill()
	if is_instance_valid(camera):
		camera.position = origem
		camera = null

func _exit_tree() -> void:
	_restaurar()

func fechar_menu() -> void:
	_restaurar()
	fechado.emit()
	queue_free()
