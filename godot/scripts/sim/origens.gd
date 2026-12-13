extends RefCounted
const Capitulos = preload("res://scripts/sim/capitulos_origem.gd")
## O avatar já faz parte do save. As duas histórias consultam o mesmo progresso,
## sem guardar outra cópia da personagem ou alterar inventário, XP ou calendário.
const TITULOS := {"feminino":"A Volta da Lua", "masculino":"A tabuleta da feira"}
const PISTAS := {"feminino":"vbarco", "masculino":"vcaixote1"}
const CARTAS := {"feminino":"origem_lua_", "masculino":"origem_banca_"}
const ROTAS := {
	"feminino": {
		"resumo": "Siga o rio que sumiu do mapa da infância.",
		"local": "Com a mão livre, examine o barco à direita da casa de Teo.",
		"volta": "Volte ao barco de Teo e examine o casco com a mão livre.",
		"epilogo_origem": "Uma criança prendeu um mapa novo no remendo do barco. O rio agora passa pela escola. Você vira a folha. No verso, em lápis azul, alguém escreveu “{nome} tinha razão”.",
		"carta": [
			"{nome}, achei seu desenho da ilha. Aquele que a professora devolveu com um rio riscado em vermelho.",
			"Você voltou da aula furiosa. Disse que tinha passado de barco ali comigo. Tinha mesmo.",
			"Mando a chave da {fazenda}. No fundo da gaveta da cozinha, deixei a metade do desenho que a água poupou."
		],
		"chegada": [
			"Bom dia, vizinha. Seu tio achou o desenho do rio?",
			"Só metade. Você lembra da Volta da Lua?",
			"Lembro. Dá uma olhada no barco perto da minha casa."
		],
		"hist_chegada": "Um risco azul acaba na dobra do papel. No verso, na sua letra de criança, ainda dá para ler “voltar na cheia”.",
		"hist_plantar": "Você risca os três primeiros canteiros no verso do mapa. Pela primeira vez em anos, o lápis volta a encostar no papel.",
		"hist_colheita": "Uma gota do regador cai no desenho. A tinta corre e enche o leito seco. Você anota a data da colheita na margem.",
		"hist_vizinho": "Seu tio insistia que eu guardasse todo pedaço do barco antigo. Agora sei por quê.",
		"lembranca_origem": "No remendo do barco há uma lua deitada. O entalhe se encaixa no seu desenho. A curva era um braço do rio que só aparecia na cheia.",
		"objetivo": "A curva no mapa",
		"pista": "Entre em casa para procurar o mapa na gaveta da cozinha."
	},
	"masculino": {
		"resumo": "Cumpra a promessa feita na banca de Almir.",
		"local": "Com a mão livre, examine o caixote à esquerda da porta da mercearia.",
		"volta": "Volte ao caixote da mercearia e examine a placa com a mão livre.",
		"epilogo_origem": "Seu polegar já não cabe na marca antiga. Você deixa uma impressão ao lado e abre o livro de pedidos. Na primeira linha da página nova, escreve “Banca de Almir e {nome}”.",
		"carta": [
			"{nome}, ainda guardo a tabuleta que você pintou no dia em que virou meu sócio. Você tinha nove anos.",
			"Quando o caminhão levou sua mudança, achei uma frase no verso. “Volto pra feira.” Já perdi a conta dos sábados.",
			"Vai aí a chave da {fazenda}. Deixei nosso livro de pedidos na gaveta da cozinha. Abra na última página."
		],
		"chegada": [
			"Bom dia, vizinho. Vim cobrar uma dívida de tinta.",
			"De tinta? Ah, a placa da feira! Ainda existe?",
			"Passe nos caixotes perto da vitrine da Lúcia. Vai lembrar."
		],
		"hist_chegada": "No livro de pedidos há uma encomenda sem preço. “Uma placa nova pra banca. Pagamento em bolinhos.” É a sua assinatura.",
		"hist_plantar": "Você escreve três riscos no livro, um por canteiro. Era assim que contava as vendas até aprender os números.",
		"hist_colheita": "Você pesa a colheita e abre o livro da banca. Um torrão de terra cai bem em cima da palavra “sócio”.",
		"hist_vizinho": "Eu era o freguês que pagava em bolinho. A Lúcia guardou os caixotes da banca. Ainda ficam perto da vitrine.",
		"lembranca_origem": "A tampa do caixote virou placa. Sob a tinta descascada, você reconhece suas letras tortas. Almir completou a frase com “Guardei seu lugar”.",
		"objetivo": "Um pedido antigo",
		"pista": "Entre em casa e abra o livro de pedidos na gaveta da cozinha."
	}
}

static func guiada(s: Object) -> bool:
	return not s.carreira.is_empty() and s.historia_guiada() and ROTAS.has(s.avatar)

static func descobriu(s: Object) -> bool:
	return guiada(s) and s.prog.stats.has(s.MemoriasLugar.PREFIXO + PISTAS[s.avatar])

## Trilha pessoal opcional. A leitura do Diário só consulta os marcos da
## partida. Não cria missões, recompensas ou um segundo progresso no save.
static func trilha(s: Object) -> Dictionary:
	if not guiada(s) or not s.prog.cumprida("chegada") or "epilogo_origem" in s.prog.historia_vista:
		return {}
	var arco: Dictionary = ROTAS[s.avatar]
	var st: Dictionary = s.prog.stats
	var prefixo: String = CARTAS[s.avatar]
	var etapa := 0
	var dica: String = arco.local
	if st.has(s.Correio.LIDA + prefixo + "fim"):
		etapa = 4
		dica = arco.volta
	elif st.has(s.Correio.LIDA + prefixo + "pista"):
		etapa = 2
		if int(st.get("pescou" if s.avatar == "feminino" else "feira_venda", 0)) > 0:
			etapa = 3
			dica = "Leia a resposta no Diário em Cartas." if st.has(s.Correio.CHEGOU + prefixo + "fim") else "Confira a resposta nas Cartas amanhã de manhã."
		elif s.avatar == "feminino":
			dica = "Pesque um peixe com a mão livre de frente para a água." if s.pesca_liberada() else "Fale com Teo a partir do dia 2 para ganhar a vara de pesca."
		else:
			dica = "Em dia de feira, envie pela caixa um produto da categoria premiada e durma."
	elif descobriu(s):
		etapa = 1
		dica = "Leia a pista no Diário em Cartas." if st.has(s.Correio.CHEGOU + prefixo + "pista") else "Procure uma pista nas Cartas amanhã de manhã."
	return {"id":"trilha_origem","titulo":TITULOS[s.avatar],"texto":dica,"atual":etapa,"meta":5}

static func paginas(s: Object, chave: String, base: Array) -> Array:
	if not guiada(s):
		return base
	if chave in Capitulos.ORDEM[s.avatar]:
		return Capitulos.paginas(s,chave,base)
	var arco: Dictionary = ROTAS[s.avatar]
	var voz: String = TITULOS[s.avatar]
	if chave in ["intro","intro_recuperacao"]:
		var carta: Array = []
		for texto in arco.carta:
			carta.append({"quem":"Tio Almir · " + voz, "texto":texto})
		if chave == "intro_recuperacao":
			carta.append({"quem":"Tio Almir","texto":"Deixei sementes de nabo. O galinheiro está vazio. Lúcia vende galinhas e ração na mercearia."})
		carta.append({"quem":"Diário","texto":arco.pista + " O menu mostra os próximos objetivos."})
		return carta
	if not arco.has(chave):
		return base
	var pags: Array = [{"quem":"Teo" if chave == "hist_vizinho" else voz, "texto":arco[chave]}]
	if chave == "hist_chegada" and not descobriu(s):
		pags.append({"quem":"Diário", "texto":arco.local})
	elif chave == "hist_colheita":
		pags.append({"quem":"Diário","texto":"Para vender, leve a colheita à caixa de remessa perto da casa."})
	elif chave == "lembranca_origem":
		pags.append({"quem":"Diário","texto":"Amanhã, confira suas cartas no Diário."})
	elif chave == "epilogo_origem":
		var proxima := "No Rancho da Foz, alguém amarrou um bilhete ao casco do barco. Procure a pista no mapa." if s.avatar=="feminino" else "Bento encontrou uma pista na pilha de lenha ao lado da oficina. Veja onde fica no mapa."
		pags.append({"quem":Capitulos.TITULOS[s.avatar],"texto":proxima})
	return pags

## A câmera, a movimentação e a saída são comuns. As falas e a reação de
## Teo mudam por carreira sem modificar o recurso compartilhado.
static func cena(s: Object, dados: Dictionary) -> Dictionary:
	if dados.get("id") != "chegada_teo" or not guiada(s):
		return dados
	var copia := dados.duplicate(true)
	var idx := 0
	for passo in copia.passos:
		if passo.t != "fala":
			continue
		passo.texto = ROTAS[s.avatar].chegada[idx]
		if passo.ator == "teo":
			passo.expressao = ("surpreso" if s.avatar == "feminino" else "rindo") if idx == 0 else "feliz"
		idx += 1
	return copia

static func continuacao(s: Object) -> Dictionary:
	return Capitulos.continuacao(s)

static func legado(s: Object) -> Dictionary:
	return Capitulos.legado(s)
