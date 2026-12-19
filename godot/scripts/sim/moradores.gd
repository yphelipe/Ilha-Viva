extends RefCounted
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
## Moradores: rotina por horario (anda de verdade pela grade, sem teleporte), dialogos por amizade/estacao/clima, presentes e amizade.
## Teo, Lúcia e Bento têm presença física. Ria continua por correspondência.
const Defs = preload("res://scripts/sim/defs.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Prosa = preload("res://scripts/sim/prosa_vila.gd")
const Agenda = preload("res://scripts/sim/agenda_npc.gd")
const T: int = Defs.TILE
const VEL: float = 34.0                      # px/s (o jogador anda a 70)
const PONTOS_MAX: int = 1000
const TIERS := [[0, "desconhecido"], [100, "conhecido"], [300, "amigo"], [600, "proximo"]]

## rotina: [{de: minuto, cell: [x,y] | null (ausente/fora do mapa)}] por tipo de dia. Dia de semana: "util" (Seg-Sex), "fim" (Sab-Dom). Chuva/neve: "abrigo".
const RIA_EM_CENA := false
const DADOS := {
	"ria": {
		"nome": "Ria",
		"descricao": "Botânica da foz, investiga a recuperação dos juncos.",
		"entrada": [
			116,
			23
		],
		"aniversario": [
			2,
			8
		],
		"gosta": [
			"flor",
			"tomate"
		],
		"adora": [
			"flor"
		],
		"nao_gosta": [
			"pedra"
		],
		"rotina": {
			"util": [
				{
					"de": 360,
					"cell": null
				},
				{
					"de": 440,
					"cell": [
						64,
						11
					]
				},
				{
					"de": 750,
					"cell": [
						57,
						21
					]
				},
				{
					"de": 940,
					"cell": [
						30,
						19
					]
				},
				{
					"de": 1090,
					"cell": null
				}
			],
			"fim": [
				{
					"de": 360,
					"cell": null
				},
				{
					"de": 520,
					"cell": [
						57,
						21
					]
				},
				{
					"de": 960,
					"cell": [
						20,
						19
					]
				},
				{
					"de": 1080,
					"cell": null
				}
			],
			"abrigo": [
				{
					"de": 360,
					"cell": null
				},
				{
					"de": 560,
					"cell": [
						114,
						26
					]
				},
				{
					"de": 700,
					"cell": null
				}
			]
		},
		"falas": {
			"desconhecido": [
				"Sou Ria. Guardo uma folha de cada margem. Quer ver a de hoje?"
			],
			"conhecido": [
				"Aquele teu tomate virou uma página inteira no meu caderno."
			],
			"amigo": [
				"Teo ri quando digo que o junco pesca antes dele. Já viu quantos ovos ficam presos no talo?"
			],
			"proximo": [
				"Minha avó secava folhas entre as páginas. Ainda acho uma ou outra quando volto pra casa."
			]
		},
		"falas_clima": {
			"chuva": [
				"As gotas ficam na ponta da folha por um segundo. Olha!"
			],
			"sol": [
				"Vou secar umas amostras antes que o vento mude."
			],
			"neve": [
				"O gelo esconde a margem. Hoje vou desenhar de memória."
			]
		},
		"reacao_presente": {
			"adora": "Posso prensar e escrever seu nome ao lado?",
			"gosta": "Que cor linda!",
			"neutro": "Obrigada!",
			"nao_gosta": "Já tenho uma coleção dessas."
		},
		"residencia": "acampamento",
		"falas_estacao":{0:["Primeira folha da primavera!"],1:["Uma tarde quente pede uma sombra larga."],2:["As folhas caem, mas o solo guarda a cor."],3:["No frio acompanho as águas abertas."]}},
	"teo": {
		"nome": "Teo", "descricao": "Vizinho tímido que vive da pesca; fala pouco e observa tudo.",
		"entrada": [60, 11], "aniversario": [1, 12],
		"gosta": ["truta", "carpa", "ensopado"], "adora": ["truta"], "nao_gosta": ["nabo"],
		"rotina": {
			"util": [{"de": 360, "cell": null}, {"de": 420, "cell": [65, 9]}, {"de": 660, "cell": [58, 21]}, {"de": 750, "cell": [61, 12]}, {"de": 840, "cell": [30, 17]}, {"de": 1080, "cell": null}],
			"fim": [{"de": 360, "cell": null}, {"de": 480, "cell": [65, 9]}, {"de": 720, "cell": [58, 21]}, {"de": 960, "cell": [20, 19]}, {"de": 1140, "cell": null}],
			"abrigo": [{"de": 360, "cell": null}],
		},
		"falas": {
			"desconhecido": ["... Oi.", "Você chegou à fazenda. Eu pesco ali na lagoa.", "Não repare. Eu falo pouco."],
			"conhecido": ["A lagoa está calma hoje.", "Já plantou muita coisa? Eu só sei de peixe.", "Nunca entendi como uma galinha consegue correr tão depressa."],
			"amigo": ["Sabe, com você eu falo mais. Estranho.", "Quer saber um segredo? A truta gosta da chuva.", "Pesque de manhã. A água acorda cedo."],
			"proximo": ["Sua fazenda virou meu lugar favorito.", "Obrigado pela amizade. De verdade.", "Se um dia eu sumir, estou na lagoa."],
		},
		"falas_clima": {"chuva": ["Com chuva o som das gotas encobre até o meu assobio."], "neve": ["Frio demais. A lagoa quase congela."], "sol": ["Dia bom pra pescar."]},
		"falas_estacao": {0: ["Na primavera os peixes voltam."], 1: ["No verão o bagre morde qualquer coisa."], 2: ["No outono a carpa engorda."], 3: ["No inverno só a truta aguenta."]},
		"reacao_presente": {"adora": "Isso... é perfeito. Obrigado!", "gosta": "Que gentileza. Gostei.", "neutro": "Ah. Obrigado.", "nao_gosta": "Hm. Não é bem pra mim."},
	},
	"bento": {
		"nome": "Bento", "descricao": "Marceneiro da vila: mede duas vezes, corta uma, e conhece cada viga da região.",
		"entrada": [69, 19], "aniversario": [3, 20], "fixo": {"sala": "oficina"},
		"gosta": ["ensopado", "caldo_peixe", "batata_doce"], "adora": ["bolinho_bagre"], "nao_gosta": ["tomate"],
		"rotina": {"util": [{"de": 360, "cell": null}], "fim": [{"de": 360, "cell": null}], "abrigo": [{"de": 360, "cell": null}]},
		"falas": {
			"desconhecido": ["Cuidado com a serragem. Gruda em tudo.", "Você que toca a fazenda? O galinheiro é obra minha, sabia?", "Preciso de madeira boa e de silêncio. O resto eu resolvo."],
			"conhecido": ["O telhado da cabana velha cedeu no inverno. Tenho as tábuas, falta o ânimo.", "Teo me paga em peixe. Eu aceito, ele pesca melhor do que paga.", "Madeira boa não se apressa. Ela avisa quando está pronta."],
			"amigo": ["Se quiser, um dia eu ensino a medir sem régua.", "A cabana abandonada tem boa estrutura. Só precisa de braços e de tempo.", "Lúcia vende o prego, eu faço o resto. Funciona há anos."],
			"proximo": ["Pode contar com uma viga minha onde precisar.", "Você me lembrou por que comecei a trabalhar com madeira.", "Quando a cabana for reformada, a primeira cadeira é sua."],
		},
		"falas_clima": {"chuva": ["Chuva faz o telhado cantar. E eu conto as goteiras."], "neve": ["Neve: a lenha dura mais e a prosa também."], "sol": ["Dia de sol é dia de serrar de porta aberta."]},
		"falas_estacao": {0: ["Primavera: todo mundo lembra que tem cerca para consertar."], 1: ["No verão a madeira seca depressa. Eu agradeço."], 2: ["Outono é tempo de empilhar lenha para o inverno."], 3: ["No inverno eu faço os móveis. A oficina é quente."]},
		"reacao_presente": {"adora": "Isso... é o melhor que me deram em anos.", "gosta": "Ora, obrigado. Vai bem com a tarde.", "neutro": "Hum. Obrigado.", "nao_gosta": "Obrigado, mas isso eu deixo para outro."},
	},
	"lucia": {
		"nome": "Lúcia", "descricao": "Dona da mercearia: atende no balcão, anota tudo no caderno e sabe a vida de todo mundo.",
		"entrada": [50, 18], "aniversario": [2, 5], "fixo": {"sala": "mercearia", "sai_fora_do_horario": true},
		"gosta": ["tomate", "omelete", "salada", "batata_doce"], "adora": ["sopa_tomate"], "nao_gosta": ["bagre"],
		# H1: no horario da loja (08h-20h) ela e do balcao (cell null = fora do mapa); ao fechar, sai pela porta e passeia pela praca; com chuva/neve fica dentro.
		"rotina": {"util": [{"de": 360, "cell": null}, {"de": 1200, "cell": [58, 19]}, {"de": 1260, "cell": null}],
			"fim": [{"de": 360, "cell": null}, {"de": 1200, "cell": [54, 19]}, {"de": 1320, "cell": null}],
			"abrigo": [{"de": 360, "cell": null}]},
		"falas": {
			"desconhecido": ["Se quiser ver os preços, tenho o catálogo na mercearia.", "É você que cuida da fazenda? Teo comentou. Pouco, mas comentou.", "Aqui o pedido chega na manhã seguinte. Sem pressa, sem sumiço."],
			"conhecido": ["Já viu o tamanho dos nabos que o pessoal traz à feira?", "Anoto cada compra no meu caderno. Até as minhas.", "A manhã é a melhor hora: o pão ainda está quente."],
			"amigo": ["Sabe o que mais vende por aqui? Semente na primavera. Todo mundo se anima.", "Guardei o melhor tomate para você. Não conta pra ninguém.", "Você trouxe vida pra esse povoado, sabia?"],
			"proximo": ["Se um dia quiser trocar de ramo, o balcão tem lugar pra você.", "Minha mercearia é também sua casa. Venha sempre.", "Obrigada por ficar. De verdade."],
		},
		"falas_clima": {"chuva": ["Dia de chuva vende prosa. Hoje, só prosa."], "neve": ["Com neve ninguém sai. Mas o catálogo continua aberto."], "sol": ["Dia de sol pede janela aberta e cliente."]},
		"falas_estacao": {0: ["Primavera: semente, semente, semente."], 1: ["No verão, tudo que é fresco vai embora cedo."], 2: ["Outono é tempo de conservar. Pergunte-me como."], 3: ["No inverno, o fogão é o ponto de encontro."]},
		"reacao_presente": {"adora": "Que coisa mais linda! Vou guardar com carinho.", "gosta": "Ah, que cuidado. Obrigada!", "neutro": "Obrigada pela lembrança.", "nao_gosta": "Hum... vou guardar para alguém que goste."},
	},
}

var lay: Object
var agendas: Dictionary = {}
var estado: Dictionary = {}       # id -> {pos: Vector2, presente: bool, caminho: Array[Vector2i], alvo_idx: int, wp: int, facing: String}
var amizades: Dictionary = {}     # id -> {pontos:int, falou_hoje:bool, presenteou_hoje:bool, presentes_semana:int}

func _init(layout: Object) -> void:
	lay = layout
	agendas = Agenda.carregar(DADOS.keys())
	for id in DADOS.keys():
		estado[id] = {"pos": Vector2.ZERO, "presente": false, "caminho": [], "wp": -1, "facing": "baixo"}
		amizades[id] = {"pontos": 0, "falou_hoje": false, "presenteou_hoje": false, "presentes_semana": 0}

static func _centro(c: Vector2i) -> Vector2:
	return Vector2(c.x * T + T * 0.5, c.y * T + T - 2)

func tipo_de_dia(dia_semana_idx: int, clima: String) -> String:
	if clima in ["chuva", "neve"]:
		return "abrigo"
	return "fim" if dia_semana_idx >= 5 else "util"

## Barraca do morador na feira de hoje: {dono, vende, fala} ou {} (so quem tem barraca vai a feira).
static func barraca_de(id: String, feira_ev: Dictionary) -> Dictionary:
	for b in feira_ev.get("barracas", []):
		if String(b.dono) == id:
			return b
	return {}

## Rotina do dia de feira: sai de casa meia hora antes de abrir, fica na barraca da praca ate fechar, volta para casa (entrada) e some.
func rotina_feira(id: String, feira_ev: Dictionary) -> Array:
	var pc: Array = [55,21] if id == "ria" else feira_ev.praca
	var d: Dictionary = DADOS[id]
	return [{"de": 360, "cell": null}, {"de": int(feira_ev.abre) - 30, "cell": [int(pc[0]), int(pc[1])]},
			{"de": int(feira_ev.fecha), "cell": [int(d.entrada[0]) - (0 if id == "ria" else 1), int(d.entrada[1])]}, {"de": int(feira_ev.fecha) + 60, "cell": null}]

# Visita em dias de retorno da maré. O caminho é o mesmo da caminhada
# normal, com saídas pela porta e volta física antes do fim da jornada.
# Lúcia tem 85 células até a banca. Depois de fechar a loja, caminha em
# passo rápido para ainda conseguir voltar antes das duas da manhã.
const PASSO_LUCIA_MARES := 56.0
const VISITA_MARES := {
	"teo": [{"de":360,"cell":null},{"de":420,"cell":[70,62]},{"de":1020,"cell":null}],
	"lucia": [{"de":360,"cell":null},{"de":1200,"cell":[64,63]},{"de":1400,"cell":null}]
}
const VISITA_CHUVA := {
	"teo": [{"de":360,"cell":null},{"de":540,"cell":[70,62]},{"de":960,"cell":null}],
	"lucia": [{"de":360,"cell":null},{"de":1200,"cell":[64,63]},{"de":1370,"cell":null}]
}
var visita_oficio:=false
var visita_mares:=false

func _visita(id:String, minuto:float, clima:String) -> String:
	if id=="lucia" and visita_oficio and not visita_mares and clima not in ["neve","chuva"] and minuto>=1200:
		return "oficio"
	if not visita_mares or not VISITA_MARES.has(id) or clima=="neve" or (id=="teo" and em_casal):
		return ""
	var tipo:="mares_chuva" if clima=="chuva" else "mares"
	var roteiro:Array=VISITA_CHUVA[id] if clima=="chuva" else VISITA_MARES[id]
	if minuto<roteiro[1].de:
		return ""
	# Uma decisão tardia não manda o morador atravessar a ilha quando
	# já está na hora de voltar. Manter a visita iniciada até a porta.
	if minuto>roteiro[2].de-(145 if id=="lucia" else 270) and estado[id].get("tipo_rotina","")!=tipo:
		return ""
	return tipo

func reacao_mares(id:String, escolha:String, fase:String) -> String:
	if fase not in ["espera","premio","fim"] or escolha not in ["casa","feira"] or not VISITA_MARES.has(id):
		return ""
	if not presente(id) or estado[id].get("tipo_rotina","") not in ["mares","mares_chuva"]:
		return ""
	var ponto:Array=VISITA_MARES[id][1].cell
	if celula(id)!=Vector2i(ponto[0],ponto[1]) or not estado[id].caminho.is_empty():
		return ""
	if id=="teo":
		if escolha=="casa":
			return "Levou as sementes pra casa? Meu primeiro nabo cresceu torto. Eu regava só de um lado."
		return "Vi gente dividindo uma tigela do seu caldo. Até esqueci de olhar a linha."
	if escolha=="casa":
		return "Anotei dois saquinhos pra sua horta. Se faltar espaço, guarde um pra outra semana."
	return "Sua muda já tem destino! A vizinha que provou o caldo pediu a primeira da fila."

func _entradas(id: String, tipo: String, feira_ev: Dictionary = {}) -> Array:
	if tipo=="oficio": return [{"de":360,"cell":null},{"de":1200,"cell":[48,20]},{"de":1290,"cell":null}]
	if tipo in ["mares", "mares_chuva"]:
		return VISITA_CHUVA[id] if tipo=="mares_chuva" else VISITA_MARES[id]
	if tipo == "feira":
		return rotina_feira(id, feira_ev)
	if tipo.begins_with("especial:"):
		return agendas[tipo.substr(9)].rota
	return DADOS[id].rotina[tipo]

func _alvo_wp(id: String, tipo: String, minuto: float, feira_ev: Dictionary = {}) -> int:
	var r: Array = _entradas(id, tipo, feira_ev)
	var idx: int = 0
	for i in range(r.size()):
		if float(r[i].de) <= minuto:
			idx = i
	return idx

## Novo dia: cada morador volta ao estado inicial do dia (ausente/fora do mapa) e zera os contadores diarios.
func novo_dia(dia: int) -> void:
	visita_oficio=false
	visita_mares=false
	for id in estado.keys():
		var e: Dictionary = estado[id]
		e.presente = false
		e.caminho = []
		e.wp = -1
		e.saindo = false
		e.espera = 0.0
		e.erase("tipo_rotina")
		e.erase("casa")
		amizades[id].falou_hoje = false
		amizades[id].presenteou_hoje = false
		if (dia - 1) % 7 == 0:
			amizades[id].presentes_semana = 0

func _bfs(de: Vector2i, para: Vector2i, evitar: Array = []) -> Array:
	var pais: Dictionary = {de: de}
	var fila: Array[Vector2i] = [de]
	var i: int = 0
	while i < fila.size() and not pais.has(para):
		var c: Vector2i = fila[i]
		i += 1
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v: Vector2i = c + d
			if pais.has(v) or lay.bloqueada(v) or lay.terreno(v) == "w" or v in evitar:
				continue
			if lay.gatilho(v).get("tipo", "") == "entrar_casa":
				continue
			pais[v] = c
			fila.append(v)
	if not pais.has(para):
		return []
	var cam: Array = []
	var cur: Vector2i = para
	while cur != de:
		cam.push_front(cur)
		cur = pais[cur]
	return cam

func celula(id: String) -> Vector2i:
	var p: Vector2 = estado[id].pos
	return Vector2i(int(floorf(p.x / T)), int(floorf((p.y - 1.0) / T)))

## Atendente fixa: o morador pertence a uma sala (ex.: Lucia na mercearia) e so existe la, dentro do horario da sala.
func fixo_na_sala(id: String, loc: String) -> bool:
	return DADOS.has(id) and DADOS[id].has("fixo") and String(DADOS[id].fixo.sala) == loc

func presente(id: String) -> bool:
	return bool(estado[id].presente)

func _livre_exterior(p: Vector2, evitar: Array) -> bool:
	var pe := Pegada.humano(p)
	for c in Pegada.celulas(pe):
		if lay.bloqueada(c, pe) or c in evitar:
			return false
	return true

## Quem é alcançado por trás pode já dividir uma célula com o jogador
## sem que as pegadas se encostem. Permitir apenas sair desse contato.
## A grade continua valendo para o planejamento, o spawn e os demais atores.
func _afastando_do_jogador(de: Vector2, para: Vector2, evitar: Array, jogador: Rect2) -> bool:
	if not jogador.has_area():
		return false
	var antes := Pegada.humano(de)
	if (para - de).dot(antes.get_center() - jogador.get_center()) <= 0.0:
		return false
	if antes.intersects(jogador) or Pegada.humano(para).intersects(jogador):
		return false
	var outros := evitar.duplicate()
	for c in Pegada.celulas(antes):
		if Pegada.toca_celula(jogador, c):
			# Retirar só a reserva do jogador. Se outro corpo também
			# ocupar essa célula, a segunda ocorrência continua bloqueando.
			outros.erase(c)
	return _livre_exterior(para, outros)

func _livre_sala(loc: String, p: Vector2, evitar: Array) -> bool:
	for c in Pegada.celulas(Pegada.humano(p)):
		if lay.sala_bloqueada(c, loc) or c in evitar:
			return false
	return true

func _ocupadas_outros(id: String, externas: Array) -> Array:
	var out: Array = externas.duplicate()
	for outro in estado:
		if outro != id and presente(String(outro)):
			out.append_array(Pegada.celulas(Pegada.humano(Vector2(estado[outro].pos))))
	return out

func _caminho_exterior(p: Vector2, destino: Vector2i, evitar: Array) -> Array:
	var de: Vector2i = _cell_pos(p)
	var cam: Array = _bfs(de, destino, evitar)
	if not cam.is_empty() and p.distance_to(_centro(de)) > 0.01:
		cam.push_front(de)
	return cam

## Avanca a rotina em tempo real (dt segundos). `dia_semana_idx`: 0=Seg..6=Dom.
## A grade reserva o espaço do jogador e dos animais. Se o jogador alcançar
## o morador na mesma célula, a pegada exata permite apenas o afastamento.
func tick(dt: float, minuto: float, clima: String, dia_semana_idx: int, ocupadas: Array = [], feira_ev: Dictionary = {}, dia: int = 0, jogador: Rect2 = Rect2()) -> void:
	for id in DADOS.keys():
		if id == "ria" and not RIA_EM_CENA:
			continue
		var visita := Agenda.selecionar(agendas,String(id),dia,clima) if feira_ev.is_empty() else ""
		if DADOS[id].has("fixo") and not bool(DADOS[id].fixo.get("sai_fora_do_horario", false)) and visita=="" and not presente(id):
			continue                    # atendente fixa de uma sala (MM12-1): nao anda pela fazenda (H1: a Lucia sai ao fechar a loja)
		var e: Dictionary = estado[id]
		var evitar: Array = _ocupadas_outros(String(id), ocupadas)
		var tipo: String = tipo_de_dia(dia_semana_idx, clima)
		if not feira_ev.is_empty() and not barraca_de(id, feira_ev).is_empty():
			tipo = "feira"                       # dia de feira: quem tem barraca vai a praca, mesmo com mau tempo (barraca coberta)
		else:
			var variante: String = visita if feira_ev.is_empty() else Agenda.selecionar(agendas, String(id), dia, clima)
			if variante != "":
				tipo = "especial:" + variante
		if feira_ev.is_empty() and visita=="":
			var turno:=_visita(id,minuto,clima)
			if turno!="":
				tipo=turno
		if id == "ria" and not feira_ev.is_empty():
			tipo = "feira"
		var wp: int = _alvo_wp(id, tipo, minuto, feira_ev)
		var entrada: Dictionary = _entradas(id, tipo, feira_ev)[wp]
		if wp != int(e.wp) or String(e.get("tipo_rotina", "")) != tipo:
			e.wp = wp
			e.tipo_rotina = tipo
			var destino: Variant = entrada.cell
			if destino == null:
				if bool(e.presente):
					e.caminho = _caminho_exterior(Vector2(e.pos), _porta(id), evitar)
					e.saindo = true
				else:
					e.caminho = []
			else:
				var alvo: Vector2i = Vector2i(int(destino[0]), int(destino[1]))
				if not bool(e.presente):
					var en := _porta(id)
					# Nao materializar o morador na celula ocupada pelos pes do jogador.
					if not _livre_exterior(_centro(en), evitar):
						e.wp = -1
						continue
					e.presente = true
					e.erase("casa")
					e.pos = _centro(en)
					e.saindo = false
				e.saindo = false
				e.caminho = _caminho_exterior(Vector2(e.pos), alvo, evitar)
		# Subpassos de até 1px: testa a pegada completa, não só a célula central.
		if bool(e.presente) and e.caminho.is_empty() and entrada.cell != null:
			var dest := Vector2i(int(entrada.cell[0]), int(entrada.cell[1]))
			if Vector2(e.pos).distance_to(_centro(dest)) > 0.05:
				e.espera = float(e.get("espera", 0.0)) + dt
				if float(e.espera) >= 0.6:
					e.espera = 0.0
					e.caminho = _caminho_exterior(Vector2(e.pos), dest, evitar)
		var passo_max:=PASSO_LUCIA_MARES if id=="lucia" and tipo in ["mares","mares_chuva"] else VEL
		var resto: float = passo_max * clampf(dt, 0.0, 0.25)
		while resto > 0.0001 and not e.caminho.is_empty():
			var prox: Vector2 = _centro(e.caminho[0])
			var d: Vector2 = prox - Vector2(e.pos)
			if d.length() <= 0.0001:
				e.caminho.pop_front()
				continue
			var passo: float = minf(minf(resto, 1.0), d.length())
			var novo: Vector2 = Vector2(e.pos).move_toward(prox, passo)
			if not _livre_exterior(novo, evitar) and not _afastando_do_jogador(e.pos, novo, evitar, jogador):
				e.espera = float(e.get("espera", 0.0)) + dt
				if float(e.espera) >= 0.6:
					e.espera = 0.0
					var alt: Array = _caminho_exterior(Vector2(e.pos), e.caminho.back(), evitar)
					if not alt.is_empty():
						e.caminho = alt
				break
			if absf(d.x) > absf(d.y):
				e.facing = "dir" if d.x > 0 else "esq"
			else:
				e.facing = "baixo" if d.y > 0 else "cima"
			e.espera = 0.0
			e.pos = novo
			resto -= passo
			if novo.distance_to(prox) < 0.0001:
				e.caminho.pop_front()
		if e.get("saindo", false) and e.caminho.is_empty() and bool(e.presente):
			var porta := _porta(id)
			if Vector2(e.pos).distance_to(_centro(porta)) < 0.05:
				e.presente = false
				e.saindo = false
				e.erase("casa")
			else:
				# BFS sem rota nao significa que chegou em casa.
				e.wp = -1

## Presenca interior e exterior sao mutuamente exclusivas. A posicao interna
## e transitoria (como a externa), e o renderer usa exatamente este estado.
const Lar = preload("res://scripts/sim/lar.gd")
var em_casal := false

func morar(ativo: bool) -> void:
	if em_casal!=ativo:
		em_casal = ativo
		estado.teo.erase("casa")
		estado.teo.wp = -1

func _porta(id: String) -> Vector2i:
	var xy: Array = lay.interior.fora if id=="teo" and em_casal else DADOS[id].entrada
	return Vector2i(xy[0],xy[1])

func _moradia(loc: String) -> Dictionary:
	if em_casal and loc=="casa":
		return Lar.ROTINA
	if loc=="casa" or (em_casal and loc=="teo"):
		return {}
	return lay.sala_dados(loc).get("residente",{})

func residente(loc: String) -> Dictionary:
	if loc == "fazenda":
		return {}
	var spec := _moradia(loc)
	if spec.is_empty():
		return {}
	var id: String = String(spec.id)
	if not estado.has(id) or presente(id):
		return {}
	var inicial: Array = spec.lugares[0]
	var base := Vector2i(int(inicial[0]), int(inicial[1]))
	var st: Dictionary = estado[id].get("casa", {})
	var posicao: Vector2 = st.get("pos", _centro(base))
	return {"id": id, "pos": posicao, "cell": _cell_pos(posicao), "facing": String(st.get("facing","baixo")), "andando": not st.get("caminho",[]).is_empty()}

static func _cell_pos(p: Vector2) -> Vector2i:
	return Vector2i(int(floorf(p.x / T)), int(floorf((p.y - 1.0) / T)))

## Escolha segura SOMENTE na inicializacao/retorno ou ao carregar um save
## antigo. Durante a caminhada o morador espera/replaneja, nao teleporta.
func preparar_residencia(loc: String, ocupadas: Array = []) -> void:
	var r: Dictionary = residente(loc)
	if r.is_empty():
		return
	var id: String = String(r.id)
	var spec := _moradia(loc)
	var st: Dictionary = estado[id].get("casa", {})
	if not st.is_empty() and _livre_sala(loc, Vector2(st.pos), ocupadas):
		return
	for xy in spec.lugares:
		var c := Vector2i(int(xy[0]),int(xy[1]))
		if not _livre_sala(loc, _centro(c), ocupadas):
			continue
		estado[id].casa = {"pos": _centro(c), "facing": "baixo", "caminho": [], "alvo": Vector2i(-1,-1), "espera": 0.0}
		return

func _bfs_sala(loc: String, de: Vector2i, para: Vector2i, evitar: Array) -> Array:
	if lay.sala_bloqueada(para,loc) or para in evitar:
		return []
	var pais: Dictionary = {de: de}
	var fila: Array[Vector2i] = [de]
	var i: int = 0
	while i < fila.size() and not pais.has(para):
		var c: Vector2i = fila[i]
		i += 1
		for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var v: Vector2i = c + dir
			if pais.has(v) or lay.sala_bloqueada(v,loc) or v in evitar or lay.sala_saida(v,loc):
				continue
			pais[v] = c
			fila.append(v)
	if not pais.has(para):
		return []
	var caminho: Array = []
	var cur: Vector2i = para
	while cur != de:
		caminho.push_front(cur)
		cur = pais[cur]
	return caminho

## Rotina simples no interior: ocupa locais de atividade e anda entre eles
## usando os mesmos frames e velocidade da caminhada exterior. Quando a sala
## nao esta sendo vista, a simulacao continua a mesma (sem custo de desenho).
func tick_residencias(dt: float, minuto: float, loc_jogador: String, ocupadas: Array = []) -> void:
	for loc in lay.salas.keys()+["casa"]:
		var spec := _moradia(loc)
		if spec.is_empty():
			continue
		var id: String = String(spec.id)
		if presente(id):
			estado[id].erase("casa")
			continue
		var evitar: Array = ocupadas if loc_jogador == loc else []
		# A grade conservadora pode compartilhar uma célula entre duas pegadas
		# fisicamente separadas. Não reaplicar o spawn a um residente ativo.
		# Recuperação explícita continua nos portais e no carregamento do save.
		if estado[id].get("casa", {}).is_empty():
			preparar_residencia(String(loc), evitar)
		var st: Dictionary = estado[id].get("casa", {})
		if st.is_empty():
			continue
		var xy: Array = spec.rotina[0].cell
		for a in spec.rotina:
			if float(a.de) <= minuto:
				xy = a.cell
		var alvo := Vector2i(int(xy[0]),int(xy[1]))
		var de: Vector2i = _cell_pos(Vector2(st.pos))
		if st.alvo != alvo:
			st.alvo = alvo
			st.caminho = _bfs_sala(String(loc),de,alvo,evitar)
			st.espera = 0.0
		elif st.caminho.is_empty() and de != alvo:
			st.espera = float(st.espera) + dt
			if float(st.espera) >= 0.6:
				st.espera = 0.0
				st.caminho = _bfs_sala(String(loc),de,alvo,evitar)
		var resto: float = VEL * clampf(dt, 0.0, 0.25)
		while resto > 0.0001 and not st.caminho.is_empty():
			var prox: Vector2 = _centro(st.caminho[0])
			var delta: Vector2 = prox - Vector2(st.pos)
			if delta.length() <= 0.0001:
				st.caminho.pop_front()
				continue
			var passo: float = minf(minf(resto, 1.0), delta.length())
			var novo: Vector2 = Vector2(st.pos).move_toward(prox, passo)
			if not _livre_sala(String(loc), novo, evitar):
				st.caminho = []
				st.espera = 0.0
				break
			if absf(delta.x) > absf(delta.y):
				st.facing = "dir" if delta.x > 0 else "esq"
			else:
				st.facing = "baixo" if delta.y > 0 else "cima"
			st.pos = novo
			resto -= passo
			if novo.distance_to(prox) < 0.0001:
				st.caminho.pop_front()

func andando(id: String) -> bool:
	return bool(estado[id].presente) and not estado[id].caminho.is_empty()

# ---------------------------------------------------------------- amizade
static func tier_de(pontos: int) -> String:
	var t: String = TIERS[0][1]
	for q in TIERS:
		if pontos >= int(q[0]):
			t = String(q[1])
	return t

func tier(id: String) -> String:
	return tier_de(int(amizades[id].pontos))

func _ganha(id: String, n: int) -> void:
	amizades[id].pontos = clampi(int(amizades[id].pontos) + n, 0, PONTOS_MAX)

## O morador comenta sinais visíveis no mapa, sem criar flags no save.
## Cada mudança rende um comentário próprio de cada morador.
const QUINTAL := {
	"porteira": {
		"teo": "Abriu a porteira? Bom. Minha vara sempre enroscava ali.",
		"bento": "Abriu a porteira com uma mão só? Acertei a dobradiça!",
		"lucia": "Com a porteira aberta, aposto que uma galinha chega à loja antes de mim."
	},
	"pedra": {
		"teo": "Tirou a pedra da margem? Era meu banco. Tudo bem... cabem dois agora.",
		"bento": "Aquela pedra da lagoa que você tirou dava um bom peso de bancada.",
		"lucia": "Você tirou a pedra da lagoa! Já perdi dois ovos tropeçando nela."
	},
	"roca": {
		"teo": "A roça chegou à lagoa. Se ouvir um assobio por ali, sou eu.",
		"bento": "Medi sua roça nova em passos. Meu pai media tudo assim.",
		"lucia": "Vi os canteiros novos. Vou ter que escrever menor no caderno!"
	},
	"irrigacao": {
		"teo": "O barulho do gotejo parece peixe beliscando a isca. Fico de olho.",
		"bento": "O apoio do seu reservatório deu trabalho. Água pesa mais do que parece.",
		"lucia": "Agora que tem gotejo, sobra um tempinho pro café depois que eu fechar?"
	},
	"cabana": {
		"teo": "A cabana ganhou telhado. Agora dá pra esperar a chuva passar por lá.",
		"bento": "Na reforma da cabana, salvei a viga onde meu pai gravou as iniciais.",
		"lucia": "Voltei a passar pela cabana reformada. Tinha saudade do cheiro de lenha."
	}
}

func _prosa_quintal(id: String, rodada: int, normal: String) -> String:
	if id not in ["teo","lucia","bento"] or lay == null:
		return normal
	var reformada: bool = lay.cond_fn.is_valid() and lay.ativo("cabana") and not lay.ativo("ruina")
	# Bento não pede para reformar uma cabana já entregue.
	if reformada and id == "bento" and "cabana" in normal:
		return QUINTAL.cabana.bento
	# Uma lembrança a cada três conversas, começando no reencontro.
	if rodada % 3 != 1:
		return normal
	var assuntos: Array[String] = []
	if lay.porteira_aberta:
		assuntos.append("porteira")
	if lay.cond_fn.is_valid() and not lay.ativo("pedra2"):
		assuntos.append("pedra")
	if lay.terreno(Vector2i(22,15)) == "f":
		assuntos.append("roca")
	if lay.gatilho(Vector2i(16,14)).get("tipo","") == "reservatorio":
		assuntos.append("irrigacao")
	if reformada:
		assuntos.append("cabana")
	if assuntos.is_empty():
		return normal
	var tema: String = assuntos[floori(rodada / 3.0) % assuntos.size()]
	return QUINTAL[tema][id]

## Conversa: 1a do dia rende +20. A fala depende de amizade, clima e estacao (determinista por dia, sem repetir a anterior de forma obvia).
func conversar(id: String, dia: int, estacao_idx: int, clima: String, feira_ev: Dictionary = {}) -> Dictionary:
	var a: Dictionary = amizades[id]
	var d: Dictionary = DADOS[id]
	var rodada: int = int(a.get("conversas", 0))
	var bar: Dictionary = barraca_de(id, feira_ev) if not feira_ev.is_empty() else {}
	var texto: String
	if not bar.is_empty() and presente(id) and rodada % 2 == 0:
		texto = bar.fala
	elif Prosa.HISTORIAS.has(id):
		var dia_local := (dia - 1) % Defs.DIAS_ESTACAO + 1
		if feira_ev.is_empty() and not a.falou_hoje and d.aniversario == [estacao_idx, dia_local]:
			texto = Prosa.ANIVERSARIO[id]
		else:
			var parada := celula(id) if presente(id) and not andando(id) else Vector2i(-1,-1)
			texto = Prosa.cotidiana(id, d, tier(id), rodada, estacao_idx, clima, presente(id), parada)
			if feira_ev.is_empty():
				texto = _prosa_quintal(id, rodada, texto)
	else:
		# Moradores de correspondência mantêm a seleção original.
		var roll: int = (dia * 7 + rodada * 3) % 5
		var linhas: Array = d.falas[tier(id)]
		if roll <= 2:
			texto = linhas[(dia + rodada + roll) % linhas.size()]
		elif roll == 3 and d.falas_clima.has(clima):
			texto = d.falas_clima[clima][0]
		else:
			texto = d.falas_estacao[estacao_idx][0]
	var ganhou: int = 0
	if not bool(a.falou_hoje):
		a.falou_hoje = true
		ganhou = 20
		_ganha(id, ganhou)
	a.conversas = rodada + 1
	return {"nome": d.nome, "texto": texto, "pontos": ganhou, "tier": tier(id)}

func reacao_de(id: String, item: String) -> String:
	var d: Dictionary = DADOS[id]
	if item in d.adora:
		return "adora"
	if item in d.gosta:
		return "gosta"
	if item in d.nao_gosta:
		return "nao_gosta"
	return "neutro"

## Presente: 1 por dia, max 2 por semana. Aniversario multiplica por 4. Devolve {ok, motivo, reacao, texto, pontos}.
func presentear(id: String, item: String, dia: int, estacao_idx: int, dia_da_estacao: int) -> Dictionary:
	var a: Dictionary = amizades[id]
	if not Defs.ITENS.has(item) or String(Defs.ITENS[item].get("tipo", "")) in ["semente", "racao"]:
		return {"ok": false, "motivo": "item_invalido"}
	if bool(a.presenteou_hoje):
		return {"ok": false, "motivo": "ja_presenteou_hoje"}
	if int(a.presentes_semana) >= 2:
		return {"ok": false, "motivo": "limite_semanal"}
	var r: String = reacao_de(id, item)
	var base: int = {"adora": 80, "gosta": 45, "neutro": 20, "nao_gosta": -20}[r]
	var niver: bool = estacao_idx == int(DADOS[id].aniversario[0]) and dia_da_estacao == int(DADOS[id].aniversario[1])
	if niver and base > 0:
		base *= 4
	a.presenteou_hoje = true
	a.presentes_semana = int(a.presentes_semana) + 1
	_ganha(id, base)
	var pares: Dictionary = Prosa.PRESENTES.get(id, {})
	var resposta: String = pares[item][0] if pares.has(item) else DADOS[id].reacao_presente[r]
	return {"ok": true, "motivo": "", "reacao": r, "texto": resposta, "pontos": base, "aniversario": niver}

func para_dict() -> Dictionary:
	var o: Dictionary = {}
	for id in amizades.keys():
		var a: Dictionary = amizades[id]
		o[id] = {"pontos": int(a.pontos), "falou_hoje": bool(a.falou_hoje), "presenteou_hoje": bool(a.presenteou_hoje), "presentes_semana": int(a.presentes_semana), "conversas": int(a.get("conversas", 0))}
	return o

static func validar(d: Variant) -> String:
	if not d is Dictionary:
		return "amizades invalidas"
	for id in d.keys():
		if not DADOS.has(id) or not d[id] is Dictionary:
			return "morador desconhecido: " + str(id)
		var a: Dictionary = d[id]
		for k in ["pontos", "presentes_semana", "conversas"]:
			if not a.has(k) or not EstoqueTx.quantidade_valida(a[k]):
				return "campo de amizade invalido: " + k
		for flag in ["falou_hoje", "presenteou_hoje"]:
			if a.has(flag) and not a[flag] is bool:
				return "flag de amizade invalida"
		if int(a.pontos) > PONTOS_MAX or int(a.presentes_semana) > 7:
			return "amizade fora de faixa"
	return ""

func de_dict(d: Dictionary) -> void:
	for id in d.keys():
		var a: Dictionary = d[id]
		amizades[id] = {"pontos": int(a.pontos), "falou_hoje": bool(a.get("falou_hoje", false)), "presenteou_hoje": bool(a.get("presenteou_hoje", false)), "presentes_semana": int(a.presentes_semana), "conversas": int(a.conversas)}
