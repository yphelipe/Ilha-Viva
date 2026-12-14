extends RefCounted
const Origens = preload("res://scripts/sim/origens.gd")
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
## Progresso do jogador: estatisticas de eventos, missoes (historia inicial + metas), melhorias de ferramentas e marcos de historia vistos.
## Tudo e dado + regra pura (sem UI): a FarmSim chama `contar`/`avaliar` a cada evento e salva `para_dict`.
const Defs = preload("res://scripts/sim/defs.gd")

## Grupos de eventos "prefixo_<id>" contados tambem pelo prefixo (cozinhou_omelete -> cozinhou).
const PREFIXOS := ["pescou", "cozinhou", "fabricou", "comprou", "comeu", "conversou", "presenteou"]

## Cadeia de historia (tutorial jogavel) + metas de longo prazo. chave: s:<evento> | nivel:<pericia> | galinhas | mel:<melhoria> | amizade:<id> | dia | ouro_vendido
## requer: missoes que precisam estar cumpridas antes de aparecer. rec: {ouro, itens}.
const MISSOES := [
	{"id": "chegada", "titulo": "Conhecer a casa", "texto": "Entre em casa pela porta e dê uma olhada no seu novo lar.", "chave": "s:entrou_casa", "min": 1, "rec": {"ouro": 20}, "requer": []},
	{"id": "lavrar", "titulo": "Preparar a terra", "texto": "Com a enxada, lavre 3 canteiros de terra no campo.", "chave": "s:lavrar", "min": 3, "rec": {"ouro": 10}, "requer": ["chegada"]},
	{"id": "plantar", "titulo": "Semear", "texto": "Escolha as sementes e plante 3 canteiros lavrados.", "chave": "s:plantar", "min": 3, "rec": {"ouro": 10}, "requer": ["lavrar"]},
	{"id": "regar", "titulo": "Regar", "texto": "Encha o regador na lagoa e regue 3 canteiros. Planta seca não cresce.", "chave": "s:regar", "min": 3, "rec": {"ouro": 10}, "requer": ["plantar"]},
	{"id": "galinheiro", "titulo": "Primeiro ovo", "texto": "Pela manhã, pegue os ovos do galinheiro. Elas só botam se forem alimentadas.", "chave": "s:ovos", "min": 1, "rec": {"itens": {"racao": 4}}, "requer": ["regar"]},
	{"id": "colheita", "titulo": "Primeira colheita", "texto": "Regue todos os dias; o nabo leva 4 dias. Colha 3 nabos.", "chave": "s:colher", "min": 3, "rec": {"ouro": 30}, "requer": ["regar"]},
	{"id": "vender", "titulo": "Vender na caixa", "texto": "Abra a caixa de remessa, escolha o que vender e vá dormir: o pagamento chega de manhã.", "chave": "ouro_vendido", "min": 1, "rec": {"ouro": 40}, "requer": ["colheita"]},
	{"id": "vizinho", "titulo": "Conhecer o vizinho", "texto": "Teo mora na estrada. Procure por ele durante o dia e converse.", "chave": "s:conversou", "min": 1, "rec": {"itens": {"flor": 2}}, "requer": ["vender"]},
	{"id": "cozinhar", "titulo": "Primeira refeição", "texto": "No fogão da casa, cozinhe um prato com o que colheu.", "chave": "s:cozinhou", "min": 1, "rec": {"ouro": 30}, "requer": ["vender"]},
	{"id": "fabricar", "titulo": "Mãos à obra", "texto": "Na bancada (fogão), fabrique ração caseira ou adubo com o que você colheu.", "chave": "s:fabricou", "min": 1, "rec": {"ouro": 30}, "requer": ["cozinhar"]},
	{"id": "adubar", "titulo": "Adubo na terra", "texto": "Com a mão livre, adube 3 plantas que ainda estão crescendo: elas ganham 1 dia.", "chave": "s:adubar", "min": 3, "rec": {"ouro": 60}, "requer": ["fabricar"]},
	{"id": "pescar", "titulo": "Pescaria", "texto": "Equipe a mão, vá até a lagoa e fisgue um peixe.", "chave": "s:pescou", "min": 1, "rec": {"ouro": 30}, "requer": ["vender"]},
	# metas de longo prazo
	{"id": "bando", "titulo": "Um bando maior", "texto": "Tenha 4 galinhas (compre ou deixe chocar).", "chave": "galinhas", "min": 4, "rec": {"ouro": 100}, "requer": ["vender"]},
	{"id": "regador", "titulo": "Regador melhor", "texto": "Compre uma melhoria de regador no catálogo da estrada.", "chave": "mel:regador", "min": 1, "rec": {"ouro": 50}, "requer": ["vender"]},
	{"id": "maos", "titulo": "Mãos calejadas", "texto": "Chegue ao nível 3 de agricultura.", "chave": "nivel:agricultura", "min": 3, "rec": {"ouro": 120}, "requer": ["colheita"]},
	{"id": "amigo_teo", "titulo": "Amigo de verdade", "texto": "Alcance 300 pontos de amizade com Teo (conversas e presentes).", "chave": "amizade:teo", "min": 300, "rec": {"itens": {"ensopado": 2}}, "requer": ["vizinho"]},
	{"id": "chef", "titulo": "Cozinha de casa", "texto": "Cozinhe 8 pratos.", "chave": "s:cozinhou", "min": 8, "rec": {"ouro": 150}, "requer": ["cozinhar"]},
	{"id": "pescador", "titulo": "Pescador paciente", "texto": "Pesque 10 peixes.", "chave": "s:pescou", "min": 10, "rec": {"ouro": 150}, "requer": ["pescar"]},
	{"id": "celeiro", "titulo": "Celeiro cheio", "texto": "Colha 40 culturas ao todo.", "chave": "s:colher", "min": 40, "rec": {"ouro": 200}, "requer": ["colheita"]},
	{"id": "tomates", "titulo": "Verão vermelho", "texto": "Compre sementes de tomate no catálogo e colha 10 tomates (verão e outono). Toque de novo no slot de sementes para trocar a cultura.", "chave": "s:colheu_tomate", "min": 10, "rec": {"ouro": 150}, "requer": ["vender"]},
	{"id": "molho", "titulo": "Sopa da estação", "texto": "Cozinhe uma sopa de tomate em casa.", "chave": "s:cozinhou_sopa_tomate", "min": 1, "rec": {"itens": {"flor": 3}}, "requer": ["tomates", "cozinhar"]},
	{"id": "descanso", "titulo": "Descansar de verdade", "texto": "Compre a rede no alpendre: a energia máxima sobe.", "chave": "mel:vigor", "min": 1, "rec": {"ouro": 100}, "requer": ["vender"]},
	{"id": "viveiro", "titulo": "Peixe manejado", "texto": "Monte o viveiro da lagoa: mais lançamentos por dia sem esgotar o estoque.", "chave": "mel:lagoa", "min": 1, "rec": {"itens": {"truta": 2}}, "requer": ["pescar"]},
	{"id": "pedido1", "titulo": "Favor de vizinho", "texto": "Entregue um pedido de morador. Confira o quadro da praça.", "chave": "s:pedido_entregue", "min": 1, "rec": {"itens": {"truta": 1}}, "requer": ["vizinho"]},
	{"id": "pedido5", "titulo": "Fornecedor de confiança", "texto": "Entregue cinco pedidos de moradores.", "chave": "s:pedido_entregue", "min": 5, "rec": {"ouro": 300}, "requer": ["pedido1"]},
	{"id": "colchao", "titulo": "Dormir melhor", "texto": "Reforme a casa: compre o colchão novo no catálogo da estrada.", "chave": "mel:casa", "min": 1, "rec": {"ouro": 60}, "requer": ["vender"]},
	{"id": "bancada", "titulo": "Cozinha de verdade", "texto": "Melhore a cozinha para a bancada de pedra: pratos rendem mais energia.", "chave": "mel:cozinha", "min": 1, "rec": {"itens": {"adubo": 2}}, "requer": ["cozinhar"]},
	{"id": "roca", "titulo": "Mais terra", "texto": "Compre a Roça do leste no catálogo da estrada: 10 canteiros novos a leste da trilha da porteira (exige agricultura 2).", "chave": "mel:roca", "min": 1, "rec": {"ouro": 80}, "requer": ["vender"]},
	{"id": "roca2", "titulo": "Roça grande", "texto": "Amplie a Roça do leste ao último degrau: mais 10 canteiros.", "chave": "mel:roca", "min": 2, "rec": {"itens": {"adubo": 3}}, "requer": ["roca"]},
	{"id": "feira1", "titulo": "Dia de feira", "texto": "Em dia de feira (o Diário mostra a próxima), ponha na caixa de remessa um produto da categoria premiada e vá dormir: o pagamento sai com bônus.", "chave": "s:feira_venda", "min": 1, "rec": {"ouro": 80}, "requer": ["vender"]},
	{"id": "feira_concurso", "titulo": "Na praça", "texto": "Em dia de feira, fale com o Teo na barraca da praça (botão Concurso) e inscreva um produto seu. Basta participar.", "chave": "s:feira_concurso", "min": 1, "rec": {"ouro": 120}, "requer": ["feira1"]},
	{"id": "feira4", "titulo": "Freguês de feira", "texto": "Venda com bônus em quatro feiras (há uma por estação).", "chave": "s:feira_venda", "min": 4, "rec": {"ouro": 400}, "requer": ["feira1"]},
	{"id": "lar", "titulo": "Lar completo", "texto": "Leve a casa ao último degrau de reforma.", "chave": "mel:casa", "min": 3, "rec": {"ouro": 400}, "requer": ["colchao"]},
	{"id": "ano_um", "titulo": "Um ano na fazenda", "texto": "Passe pelas quatro estações e chegue ao primeiro dia do segundo ano.", "chave": "dia", "min": 113, "rec": {"ouro": 500}, "requer": ["vender"]},
]
## Cenas de historia (marco -> paginas). O texto usa {nome} (nome da fazendeira) e {fazenda}.
const HISTORIAS := {
	"lua_casco":[
		{"quem":"As duas margens","texto":"Uma tira de papel presa no casco. “Se o rio anda, como a gente sabe que ele vai estar no mesmo lugar amanhã?” A pergunta vem assinada pela turma da escola."},
		{"quem":"Diário","texto":"Leve o regador até a curva e a foz do Vale do Sul. O primeiro lugar que medir dá nome ao mapa. A curva acompanha as chuvas. A foz acompanha os peixes."}
	],
	"lua_medida":[
		{"quem":"Mapa da Curva","texto":"A água deixa um fio de barro no bico do regador. Você copia o contorno no papel e anota a data. Falta medir a foz.","alternativa":"O primeiro risco no mapa é a foz. Dois peixes somem debaixo de uma raiz quando você encosta o regador na água. Falta medir a curva."}
	],
	"lua_corrente":[
		{"quem":"As duas margens","texto":"Na foz a água cobre a marca do regador. Entre os dois riscos cabe o desenho de um braço inteiro do rio.","alternativa":"Perto da curva, a água bate mais baixo no regador. Você traça a margem que faltava e liga as duas marcas."},
		{"quem":"Diário","texto":"Procure o banco com vista para a água perto do rancho. Ali o papel cabe inteiro, sem dobrar."}
	],
	"lua_caderno":[
		{"quem":"As duas margens","texto":"Você prende o mapa no banco. Na primeira linha do caderno, escreve “Depois da chuva, voltem com uma cor diferente”. Há lápis de sete cores na caixa.","alternativa":"Você prende o mapa no banco. A menina que fez a pergunta desenha um peixe. A irmã já aponta outro. Faltou espaço no papel antes de acabar a tarde."},
		{"quem":"Diário","texto":"Consulte o banco ou seu Diário para acompanhar o tempo da curva.","alternativa":"Consulte o banco ou seu Diário para acompanhar a população de peixes na foz."}
	],
	"banca_molde":[
		{"quem":"Bento","texto":"Achei o molde da sua placa debaixo da lenha. Tem uma pergunta tão funda que marcou a tábua de baixo. “O que a gente come quando a feira fecha?”"},
		{"quem":"Diário","texto":"Cozinhe um prato no fogão de casa. Copie a receita no livro de Almir. O prato fica com você."}
	],
	"banca_receita":[
		{"quem":"Livro de Almir","texto":"Você anota a receita de {prato}. Na margem do livro, Almir já tinha deixado a primeira medida. “Uma cadeira a mais do que o número de convidados.”"},
		{"quem":"Diário","texto":"Escolha onde publicar a receita. No varal de Lúcia ela chega aos fregueses. No secador de Teo, aos pescadores. Examine um dos dois com a mão livre."}
	],
	"banca_convite":[
		{"quem":"Livro de Almir","texto":"Você prende a folha entre dois aventais. Lúcia deixa lápis no balcão para cada família anotar uma receita no verso.","alternativa":"Você amarra a folha no secador. Teo guarda uma cópia na marmita do primeiro barco. A outra segue com o último."},
		{"quem":"Diário","texto":"Procure o livro no banco à direita da porta da mercearia."}
	],
	"banca_mesa":[
		{"quem":"Livro de Almir","texto":"O livro mal fecha. A cada receita nova, alguém anotou o que vai levar à feira. A última página diz “Guardamos duas cadeiras. Uma é do Almir”.","alternativa":"No banco, uma marmita vazia segura o livro aberto na receita de {prato}. Cada barco deixou sua versão. Tem até uma desenhada a carvão."},
		{"quem":"Diário","texto":"A banca agora publica o calendário de vendas. Consulte o banco ou seu Diário.","alternativa":"A turma do cais anota o peixe em alta e o preço de hoje. Consulte o banco ou seu Diário."}
	],
	"rastro_origem": [{"quem":"Diário","texto":"Há uma pista na gaveta da cozinha."}],
	"lembranca_origem": [{"quem":"Diário","texto":"Uma lembrança de família ficou guardada aqui."}],
	"epilogo_origem": [{"quem":"Diário","texto":"Hoje você voltou ao lugar da sua infância."}],
	"intro": [
		{"quem": "Carta do tio Almir", "texto": "Para {nome}: a chave da casa vai junto. Esta terra me deu tudo o que tive, e agora ela é sua."},
		{"quem": "Carta do tio Almir", "texto": "A terra devolve o que se dá a ela, com paciência. Cuide do solo, dos bichos e da água, e a {fazenda} vai se firmar."},
		{"quem": "Carta do tio Almir", "texto": "Conheça os vizinhos: Teo, da estrada, sabe tudo por aqui. E não se esqueça de comer, o trabalho pesa."},
		{"quem": "Dica", "texto": "O botão de menu (canto superior) abre o Diário com os objetivos. Comece entrando em casa pela porta."},
	],
	## MM16-E: carreira "recuperacao*": o galinheiro esta vazio e a mercearia vende o necessario. Voz do tio Almir mantida.
	"intro_recuperacao": [
		{"quem": "Carta do tio Almir", "texto": "Para {nome}: a chave da casa vai junto. Esta terra me deu tudo o que tive, e agora ela é sua. Está cansada, eu sei, mas está viva."},
		{"quem": "Carta do tio Almir", "texto": "Deixei sementes de nabo e algumas moedas na gaveta. O galinheiro está vazio desde o inverno; as galinhas voltam quando você puder cuidar delas."},
		{"quem": "Carta do tio Almir", "texto": "Lúcia, na mercearia, tem sementes e ração. Bento faz as obras. Teo, da estrada, sabe da lagoa e de tudo por aqui. Vá no seu tempo."},
		{"quem": "Dica", "texto": "O botão de menu (canto superior) abre o Diário com os objetivos. Comece entrando em casa pela porta."},
	],
	## MM17: cenas ligadas a objetivos concluidos (modo Historia de carreiras novas; "hist_<id da missao>"). Cada uma e unica, pulavel e sem recompensa extra.
	"hist_chegada": [
		{"quem": "Almir", "texto": "Na gaveta da cozinha, sob um molho de chaves enferrujadas, havia um bilhete: \"Se estiver lendo isto, a casa te aceitou. O telhado sua quando chove; o fogão não reclama.\""},
		{"quem": "Dica", "texto": "O Diário (menu) guarda os próximos objetivos. Sem pressa: a fazenda espera."},
	],
	"hist_plantar": [
		{"quem": "Almir", "texto": "Primeira semente na terra. Meu pai dizia que a gente planta três coisas: o grão, a paciência e a vontade de voltar amanhã."},
	],
	"hist_colheita": [
		{"quem": "Almir", "texto": "Eu sempre guardava o primeiro nabo. Com a mão livre, leve um aos vasos da janela de casa. O resto pode ir para a caixa de remessa."},
	],
	"hist_vender": [
		{"quem": "Almir", "texto": "Dinheiro de lavoura chega devagar e sai depressa. Guarde para as sementes antes de pensar em reformas."},
		{"quem": "Dica", "texto": "Quanto mais você vende de uma mesma coisa no mesmo dia, menos o mercado paga pelas últimas unidades. Variar o que se produz rende mais."},
	],
	"hist_vizinho": [
		{"quem": "Teo", "texto": "Então é você que chegou à fazenda. Seu tio falava de você, pouco, mas falava."},
		{"quem": "Teo", "texto": "Eu fico por aqui, entre a estrada e a lagoa. Se precisar de peixe, de conversa ou de um favor, é só aparecer."},
	],
	"hist_galinheiro": [
		{"quem": "Almir", "texto": "Primeiro ovo. O galinheiro volta a ter dono. Ovo bom se come, se vende e, de vez em quando, vira pintinho."},
	],
	"hist_pescar": [
		{"quem": "Teo", "texto": "Fisgou! A lagoa gosta de quem espera. Pesque o que vai usar e devolva o resto ao tempo."},
	],
	"hist_cozinhar": [
		{"quem": "Almir", "texto": "Prato feito em casa rende mais energia do que a fruta crua. Uma panela quente resolve metade dos problemas do dia."},
	],
	"hist_bando": [
		{"quem": "Almir", "texto": "Quatro galinhas! Agora é preciso ração, abrigo e carinho, nessa ordem. Bicho bem tratado é mais feliz e mais produtivo."},
	],
	"hist_pedido1": [
		{"quem": "Teo", "texto": "Obrigado pela entrega. Aqui ninguém esquece quem ajuda. O quadro da praça sempre tem mais um pedido."},
	],
	"hist_feira1": [
		{"quem": "Teo", "texto": "Dia de feira é dia de vender com bônus e de ver todo mundo na praça. A barraca do Teo aceita concurso, se quiser participar."},
	],
	"hist_ano_um": [
		{"quem": "Almir", "texto": "Um ano inteiro. As quatro estações passaram por esta terra e a terra passou por você. A {fazenda} agora tem a sua cara."},
		{"quem": "Dica", "texto": "Obrigado por jogar este primeiro ano. Novos objetivos continuam no Diário."},
	],
	"teo_pesca": [
		{"quem": "Teo", "texto": "Você tem cara de quem ainda não pescou aqui. A lagoa guarda carpa, bagre e, de vez em quando, uma truta que não gosta de pressa."},
		{"quem": "Teo", "texto": "Esta vara era do seu tio. Fica com ela. Fique de frente para a água, com a mão livre, e espere a linha tremer: aí é só acertar a hora."},
		{"quem": "Teo", "texto": "A lagoa repõe os peixes enquanto a gente dorme, mas não é poço sem fundo. Pesque o que precisa e deixe o resto crescer."},
		{"quem": "Dica", "texto": "Vara simples recebida. A pesca está liberada: fique de frente para a lagoa com a mão livre."},
	],
	"teo_conhecido": [
		{"quem": "Teo", "texto": "Eu ia passar direto, mas... você sempre cumprimenta. Toma. Pesquei cedo hoje."},
		{"quem": "Teo", "texto": "A lagoa não tem pressa. Quem tem pressa volta de mão vazia."},
	],
	"teo_amigo": [
		{"quem": "Teo", "texto": "Posso te contar uma coisa? Meu pai pescava naquela lagoa. Eu vim aqui pra não esquecer o jeito dele."},
		{"quem": "Teo", "texto": "Você cuida da terra como ele cuidava da água. Fica com estas. Não é pagamento, é gratidão."},
	],
	"teo_proximo": [
		{"quem": "Teo", "texto": "Todo ano eu dizia que ia embora. Neste, eu não disse."},
		{"quem": "Teo", "texto": "A {fazenda} tem vida de novo, e a lagoa também. Faz uma truta com ervas pra gente, {nome}? Eu trago o resto."},
	],
}
## Eventos de amizade: a primeira vez que a amizade com o morador alcanca o patamar, a cena (HISTORIAS[id]) acontece e a recompensa vem uma unica vez.
const EVENTOS_AMIZADE := [
	{"id": "teo_conhecido", "morador": "teo", "tier": "conhecido", "rec": {"itens": {"carpa": 1}}},
	{"id": "teo_amigo", "morador": "teo", "tier": "amigo", "rec": {"itens": {"truta": 2}, "ouro": 100}},
	{"id": "teo_proximo", "morador": "teo", "tier": "proximo", "rec": {"itens": {"truta_ervas": 2}, "ouro": 250}},
]
const ATIVAS_MAX: int = 3
## Saves anteriores ao sistema de missoes (dia > 1) nao refazem o tutorial: a cadeia inicial entra como cumprida, sem recompensa.
const TUTORIAL := ["chegada", "lavrar", "plantar", "regar", "galinheiro", "colheita", "vender", "vizinho", "cozinhar", "pescar"]

var stats: Dictionary = {}
var missoes_ok: Array = []
var melhorias: Dictionary = _padrao()
## H1: servicos fisicos de ferramenta no Bento: tool -> {nivel (alvo), pronto (dia absoluto), avisado}. Enquanto ha servico a ferramenta de uso e a EMPRESTADA (nivel base): nunca indisponivel (sem softlock).
var servicos: Dictionary = {}
const FERRAMENTAS_SERVICO: Array = ["enxada", "regador", "machado", "picareta", "foice"]
var historia_vista: Array = []            # marcos consumidos pela lógica (efeitos únicos); apresentação pode estar pendente
# Marcadores em stats, já persistidos em todas as versões atuais. A ordem é a dos marcos;
# saves antigos sem marcador não reexibem conteúdo nem recebem novamente recompensas.
const HISTORIA_PENDENTE := "narrativa_pendente:"
const CHEGADA_PENDENTE := "narrativa_chegada_pendente"

func enfileirar_historia(id: String) -> bool:
	if id in historia_vista or not HISTORIAS.has(id) or id in ["intro", "intro_recuperacao"]:
		return false
	historia_vista.append(id)
	stats[HISTORIA_PENDENTE + id] = 1
	return true

func historia_pendente(id: String) -> bool:
	return int(stats.get(HISTORIA_PENDENTE + id, 0)) == 1

func proxima_historia() -> String:
	for id in historia_vista:
		if historia_pendente(String(id)):
			return String(id)
	return ""

func concluir_historia(id: String) -> bool:
	return stats.erase(HISTORIA_PENDENTE + id)

func chegada_pendente() -> bool:
	return int(stats.get(CHEGADA_PENDENTE, 0)) == 1

static func paginas_historia(s: Object, chave: String) -> Array:
	return Origens.paginas(s,chave,HISTORIAS.get(chave,[]))

static func titulo_missao(s: Object, m: Dictionary) -> String:
	if m.get("id") == "chegada" and Origens.guiada(s):
		return Origens.ROTAS[s.avatar].objetivo
	return String(m.get("titulo",""))

static func missao(id: String) -> Dictionary:
	for m in MISSOES:
		if String(m.id) == id:
			return m
	return {}

func contar(evento: String) -> void:
	stats[evento] = int(stats.get(evento, 0)) + 1
	for p in PREFIXOS:
		if evento.begins_with(p + "_"):
			stats[p] = int(stats.get(p, 0)) + 1
			return

func somar(chave: String, n: int) -> void:
	stats[chave] = int(stats.get(chave, 0)) + n

func valor(sim: Object, chave: String) -> int:
	var p: PackedStringArray = chave.split(":")
	match p[0]:
		"s": return int(stats.get(p[1], 0))
		"nivel": return sim.nivel(p[1])
		"galinhas": return sim.galinhas
		"mel": return int(melhorias.get(p[1], 0))
		"amizade": return int(sim.vizinhos.amizades[p[1]].pontos) if sim.vizinhos.amizades.has(p[1]) else 0
		"dia": return sim.day
		"ouro_vendido": return int(stats.get("ouro_vendido", 0))
	return 0

func cumprida(id: String) -> bool:
	return id in missoes_ok

func disponivel(m: Dictionary) -> bool:
	if cumprida(String(m.id)):
		return false
	for r in m.requer:
		if not cumprida(String(r)):
			return false
	return true

## Missoes visiveis agora (no maximo ATIVAS_MAX): [{id, titulo, texto, atual, meta}]
func ativas(sim: Object) -> Array:
	var out: Array = []
	for m in MISSOES:
		if disponivel(m):
			var texto: String = String(m.texto)
			if m.id == "pescar" and not sim.pesca_liberada():
				texto = "Fale com o Teo a partir do dia 2: ele entrega a vara e ensina a lagoa."
			var titulo := titulo_missao(sim,m)
			if m.id == "galinheiro" and sim.ovos_prontos > 0:
				texto = "Já tem ovo no ninho! Use a mão na porta do galinheiro para pegar."
			elif m.id == "galinheiro" and sim.galinhas == 0 and sim.pintos.is_empty() and sim.chocando.is_empty():
				var tem_racao: bool = int(sim.inv.get("racao",0)) + int(sim.entregas.get("racao",0)) > 0
				if int(sim.entregas.get("galinha",0)) > 0:
					texto = "Galinha a caminho. Quando chegar, alimente-a e procure o primeiro ovo pela manhã." if tem_racao else "Galinha a caminho. Prepare ração com nabo e flor ou compre na mercearia da Lúcia."
				elif tem_racao:
					texto = "Galinheiro vazio: encomende uma galinha na mercearia da Lúcia e colha o primeiro ovo."
				else:
					texto = "Galinheiro vazio: reserve moedas para ração antes de encomendar a galinha na mercearia da Lúcia."
			if m.id == "galinheiro" and sim.galinhas > 0 and sim.ovos_prontos == 0:
				if sim.alimentadas >= sim.galinhas:
					texto = "Tudo certo no cocho. Amanhã, procure o primeiro ovo na porta do galinheiro."
				elif int(sim.inv.get("racao",0)) >= Defs.RACAO_POR_GALINHA:
					texto = "Use a mão no cocho entre as portas do galinheiro para dar ração. Volte pela manhã."
				elif int(sim.entregas.get("racao",0)) > 0:
					texto = "Ração a caminho. Amanhã, use a mão no cocho entre as portas do galinheiro."
				elif not cumprida("colheita"):
					texto = "Sem ração? Colha 3 nabos e use a recompensa na mercearia da Lúcia. Ou faça ração com nabo e flor."
				else:
					texto = "Compre ração na mercearia da Lúcia ou prepare a sua com um nabo e uma flor."
			if m.id == "chegada" and Origens.guiada(sim):
				texto = Origens.primeiro_passo(sim)
			out.append({"id": m.id, "titulo": titulo, "texto": texto, "atual": mini(valor(sim, String(m.chave)), int(m.min)), "meta": int(m.min)})
			if out.size() >= ATIVAS_MAX:
				break
	var trilha := Origens.trilha(sim)
	if trilha.is_empty():
		trilha = Origens.continuacao(sim)
	if not trilha.is_empty():
		# O tutorial segue em primeiro lugar no HUD. O Diário reserva uma
		# linha à história para a pista não desaparecer entre metas rurais.
		out.insert(mini(1, out.size()), trilha)
		if out.size() > ATIVAS_MAX:
			out.pop_back()
	return out

## Cumpre as missoes cujas condicoes estao satisfeitas e entrega a recompensa UMA vez. Devolve os ids novos (em cascata: uma pode liberar a proxima).
func avaliar(sim: Object) -> Array:
	var novas: Array = []
	var mudou: bool = true
	while mudou:
		mudou = false
		for m in MISSOES:
			if disponivel(m) and valor(sim, String(m.chave)) >= int(m.min):
				missoes_ok.append(String(m.id))
				premiar(sim, m.id, m.rec)
				novas.append(String(m.id))
				mudou = true
	return novas

# A conquista e a cena têm vida própria. A fila guarda só IDs do catálogo,
# uma vez por marco, sem quantidades ou preços controlados pelo save.
var premios: Array = []

static func _premio(id: String) -> Dictionary:
	for e in EVENTOS_AMIZADE:
		if e.id == id:
			return e.rec
	return missao(id).get("rec", {})

static func premios_validos(ids: Variant, progresso: Dictionary) -> bool:
	if not ids is Array or ids.is_empty() or ids.size() > MISSOES.size() + EVENTOS_AMIZADE.size():
		return false
	var vistos := {}
	for id in ids:
		if not id is String or vistos.has(id) or _premio(id).is_empty():
			return false
		var campo := "historia" if missao(id).is_empty() else "missoes"
		if not id in progresso.get(campo, []):
			return false
		vistos[id] = true
	return true

func _pagar(sim: Object, rec: Dictionary) -> bool:
	var ouro: int = int(rec.get("ouro", 0))
	if not sim._cabe_ouro(ouro):
		return false
	if not EstoqueTx.lotes(sim, ["inv"], [{}], [rec.get("itens", {})]).ok:
		return false
	sim.gold += ouro
	return true

func premiar(sim: Object, id: String, rec: Dictionary) -> void:
	if not _pagar(sim, rec):
		premios.append(id)
		sim.log.append("aviso:Prêmio reservado. Libere espaço até amanhã.")

func retomar_premios(sim: Object) -> void:
	for id in premios.duplicate():
		if _pagar(sim, _premio(id)):
			premios.erase(id)
			sim.log.append("aviso:Prêmio reservado recebido!")
		else:
			sim.log.append("aviso:Prêmio guardado. Libere espaço.")

# ---------------------------------------------------------------- melhorias
static func _padrao() -> Dictionary:
	var d: Dictionary = {}
	for id in Defs.MELHORIAS.keys():
		d[id] = 0
	return d

func sono_tarde() -> int:
	return int(Defs.MELHORIAS.casa.niveis[nivel_mel("casa")].sono)

func bonus_prato() -> int:
	return int(Defs.MELHORIAS.cozinha.niveis[nivel_mel("cozinha")].prato)

func energia_max() -> int:
	return int(Defs.MELHORIAS.vigor.niveis[nivel_mel("vigor")].max)

func limite_pesca() -> int:
	return int(Defs.MELHORIAS.lagoa.niveis[nivel_mel("lagoa")].limite)

func extra_fabricacao() -> int:
	return int(Defs.MELHORIAS.cozinha.niveis[nivel_mel("cozinha")].extra)

func nivel_mel(id: String) -> int:
	return int(melhorias.get(id, 0))

## Proximo degrau de uma melhoria ({} se no maximo): {nome, preco, ...requisitos}
func proximo_degrau(id: String) -> Dictionary:
	var niveis: Array = Defs.MELHORIAS[id].niveis
	var n: int = nivel_mel(id)
	return niveis[n + 1] if n + 1 < niveis.size() else {}

## Nivel que vale para o USO: ferramenta no servico do Bento = a emprestada (base). O nivel real (nivel_mel) so sobe na retirada.
func nivel_efetivo(id: String) -> int:
	return 0 if servicos.has(id) else nivel_mel(id)

func capacidade_regador() -> int:
	return int(Defs.MELHORIAS.regador.niveis[nivel_efetivo("regador")].cap)

func reducao_enxada() -> int:
	return int(Defs.MELHORIAS.enxada.niveis[nivel_efetivo("enxada")].reducao)

## H1: machado/picareta/foice. Servico em curso = ferramenta emprestada (nivel base), como enxada e regador.
func reducao_ferramenta(tool: String) -> int:
	return int(Defs.MELHORIAS[tool].niveis[nivel_efetivo(tool)].get("reducao", 0)) if Defs.MELHORIAS.has(tool) else 0

func extra_ferramenta(tool: String) -> int:
	return int(Defs.MELHORIAS[tool].niveis[nivel_efetivo(tool)].get("extra", 0)) if Defs.MELHORIAS.has(tool) else 0

func bonus_vara() -> int:
	return int(Defs.MELHORIAS.vara.niveis[nivel_mel("vara")].bonus)

# ---------------------------------------------------------------- save
func para_dict() -> Dictionary:
	var d: Dictionary = {"stats": stats.duplicate(), "missoes": missoes_ok.duplicate(), "melhorias": melhorias.duplicate(), "historia": historia_vista.duplicate()}
	if not servicos.is_empty():
		d["servicos"] = servicos.duplicate(true)       # campo opcional: saves antigos nao o tem
	return d

static func validar(d: Variant) -> String:
	if not d is Dictionary:
		return "progresso invalido"
	var st: Variant = d.get("stats", {})
	if not st is Dictionary:
		return "stats invalidas"
	for k in st.keys():
		var v: Variant = st[k]
		if not k is String or not (v is int or v is float) or float(v) < 0.0 or float(v) > (9007199254740991.0 if k.begins_with("receita_") or k.begins_with("ouro_") or k.begins_with("gasto_") else 1.0e9) or float(v) != floorf(float(v)):
			return "stat invalida: " + str(k)
	var mo: Variant = d.get("missoes", [])
	if not mo is Array:
		return "missoes invalidas"
	var vistos: Dictionary = {}
	for id in mo:
		if not id is String or missao(id).is_empty() or vistos.has(id):
			return "missao desconhecida ou repetida: " + str(id)
		vistos[id] = true
	for id in mo:                    # uma missao cumprida exige os requisitos cumpridos (save adulterado nao pula a cadeia)
		for r in missao(id).requer:
			if not vistos.has(r):
				return "missao fora de ordem: " + str(id)
	var me: Variant = d.get("melhorias", {})
	if not me is Dictionary:
		return "melhorias invalidas"
	for k in me.keys():
		if not Defs.MELHORIAS.has(k) or not (me[k] is int or me[k] is float):
			return "melhoria desconhecida: " + str(k)
		if float(me[k]) < 0.0 or float(me[k]) >= float(Defs.MELHORIAS[k].niveis.size()) or float(me[k]) != floorf(float(me[k])):
			return "nivel de melhoria fora de faixa: " + str(k)
	var sv: Variant = d.get("servicos", {})
	if not sv is Dictionary:
		return "servicos invalidos"
	for k in sv.keys():
		var e: Variant = sv[k]
		if not k is String or not k in FERRAMENTAS_SERVICO or not e is Dictionary:
			return "servico desconhecido: " + str(k)
		if not (e.get("nivel", null) is int or e.get("nivel", null) is float) or not (e.get("pronto", null) is int or e.get("pronto", null) is float):
			return "servico malformado: " + str(k)
		var alvo: float = float(e.nivel)
		if alvo != floorf(alvo) or alvo != float(me.get(k, 0)) + 1.0 or alvo >= float(Defs.MELHORIAS[k].niveis.size()):
			return "servico fora de sequencia: " + str(k)
		if float(e.pronto) < 0.0 or float(e.pronto) > 1.0e7 or float(e.pronto) != floorf(float(e.pronto)):
			return "prazo de servico invalido: " + str(k)
	var hv: Variant = d.get("historia", [])
	if not hv is Array:
		return "historia invalida"
	for h in hv:
		if not h is String or h.length() > 32:
			return "marco de historia invalido"
	for k in st:
		if String(k).begins_with(HISTORIA_PENDENTE):
			var id: String = String(k).trim_prefix(HISTORIA_PENDENTE)
			if int(st[k]) != 1 or not HISTORIAS.has(id) or id in ["intro", "intro_recuperacao"] or not id in hv:
				return "historia pendente invalida: " + id
	if st.has(CHEGADA_PENDENTE) and (int(st[CHEGADA_PENDENTE]) != 1 or not "intro" in hv):
		return "chegada pendente invalida"
	return ""

func de_dict(d: Dictionary) -> void:
	stats = {}
	for k in d.get("stats", {}).keys():
		stats[String(k)] = int(d.stats[k])
	missoes_ok = []
	for id in d.get("missoes", []):
		missoes_ok.append(String(id))
	melhorias = _padrao()
	for k in d.get("melhorias", {}).keys():
		melhorias[String(k)] = int(d.melhorias[k])
	servicos = {}
	for k in d.get("servicos", {}).keys():
		var e: Dictionary = d.servicos[k]
		servicos[String(k)] = {"nivel": int(e.nivel), "pronto": int(e.pronto), "avisado": bool(e.get("avisado", false))}
	historia_vista = []
	for h in d.get("historia", []):
		historia_vista.append(String(h))
