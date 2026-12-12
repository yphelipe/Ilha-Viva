extends RefCounted
## O avatar já faz parte do save. As duas histórias consultam o mesmo progresso,
## sem guardar outra cópia da personagem ou alterar inventário, XP ou calendário.
const TITULOS := {"feminino":"A Volta da Lua", "masculino":"A tabuleta da feira"}
const PISTAS := {"feminino":"vbarco", "masculino":"vcaixote1"}
const ROTAS := {
	"feminino": {
		"carta": [
			"{nome}, achei seu desenho da ilha. Aquele que a professora devolveu com um rio riscado em vermelho.",
			"Você voltou da aula furiosa. Disse que tinha passado de barco ali comigo. Tinha mesmo.",
			"Mando a chave da {fazenda}. No fundo da gaveta da cozinha, deixei a metade do desenho que a água poupou."
		],
		"chegada": [
			"Bom dia, vizinha. Conheço esse papel. Cadê a outra metade?",
			"Foi o que vim descobrir. Você lembra da Volta da Lua?",
			"Lembro. Dá uma olhada no barco perto da minha casa."
		],
		"hist_chegada": "Um risco azul acaba na dobra do papel. No verso, na sua letra de criança, ainda dá para ler “voltar na cheia”.",
		"hist_plantar": "Você risca os três primeiros canteiros no verso do mapa. Pela primeira vez em anos, o lápis volta a encostar no papel.",
		"hist_colheita": "Na margem do desenho, você anota a data da colheita. A mesma curva azul aparece num entalhe no barco de Teo.",
		"hist_vizinho": "Seu tio insistia que eu guardasse todo pedaço do barco antigo. Agora sei por quê.",
		"lembranca_origem": "No remendo do barco há uma lua deitada. O entalhe se encaixa no seu desenho. A curva era um braço do rio que só aparecia na cheia.",
		"objetivo": "A curva no mapa",
		"pista": "Entre em casa para procurar o mapa na gaveta da cozinha."
	},
	"masculino": {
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
		"hist_colheita": "A primeira anotação de adulto vai no livro da banca. Um nabo deixa uma mancha de terra bem em cima da palavra “sócio”.",
		"hist_vizinho": "Eu era o freguês que pagava em bolinho. A Lúcia guardou os caixotes da banca. Ainda ficam perto da vitrine.",
		"lembranca_origem": "A tampa do caixote virou placa. Sob a tinta descascada, você reconhece suas letras tortas. Almir completou a frase com “Guardei seu lugar”.",
		"objetivo": "Um pedido antigo",
		"pista": "Entre em casa e abra o livro de pedidos na gaveta da cozinha."
	}
}

static func guiada(s: Object) -> bool:
	return not s.carreira.is_empty() and s.historia_guiada() and ROTAS.has(s.avatar)

static func paginas(s: Object, chave: String, base: Array) -> Array:
	if not guiada(s):
		return base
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
	if chave == "hist_chegada":
		pags.append({"quem":"Diário", "texto":"Com a mão livre, examine o barco perto da casa de Teo." if s.avatar == "feminino" else "Com a mão livre, examine os caixotes junto à vitrine da mercearia."})
	elif chave == "hist_colheita":
		pags.append({"quem":"Diário","texto":"Para vender, leve a colheita à caixa de remessa perto da casa."})
	elif chave == "lembranca_origem":
		pags.append({"quem":"Diário","texto":"Amanhã, confira suas cartas no Diário."})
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
