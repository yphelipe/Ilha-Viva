extends RefCounted
## As duas frases são da mesma pessoa. A primeira acompanha o presente
## aceito, a segunda pode aparecer no encontro da manhã ou tarde seguinte.
## A memória usa o histórico que a partida já guarda, nunca apenas a mochila.
const PRESENTES := {
	"teo":{
		"truta":["Uma truta! Já tenho o jantar perfeito.", "Assei sua truta na folha. Até a ponta da cauda ficou crocante."],
		"carpa":["Olha a curva dessa carpa. Que bonita!", "A carpa de ontem deu caldo pra mim e pro Bento. Ele repetiu."],
		"ensopado":["Nabo assim, bem cozido, eu gosto. Obrigado.", "Raspei a panela do seu ensopado. Agora entendo o gosto pelo nabo."],
		"nabo":["Nabo cru? Hum... prefiro no ensopado.", "Ralei aquele nabo bem fininho. Mesmo assim, o cheiro ficou na mão."],
		"flor":["Cabe na fita do chapéu. Olha.", "Um vento levou sua flor. Ficou boiando até eu perder de vista."],
		"laranja":["Vou levar essa laranja no bolso.", "Descasquei sua laranja com uma mão só. A linha deu dois nós."],
		"madeira":["Com essa ponta dá pra fazer uma boia.", "A boia que fiz com sua madeira ficou torta. Flutua de lado!"],
		"queijo_fresco":["Queijo fresco? Vou pegar a faca pequena.", "Botei um pouco do seu queijo no pão. E depois o resto."],
	},
	"lucia":{
		"sopa_tomate":["Sopa de tomate! Fecho o caderno por essa.", "Ontem veio gente atrás da sua sopa. Era só o cheiro na rua!"],
		"tomate":["Esse tomate merece sal e mais nada.", "Aquele tomate seu nem chegou à cozinha. Comi ali na porta."],
		"omelete":["Chegou na hora. Eu ia pular o almoço!", "A omelete de ontem salvou minha tarde. Até acertei o troco."],
		"salada":["Que salada bonita! Quase dá dó de comer.", "Na sua salada tinha uma flor que eu usava atrás da orelha."],
		"batata_doce":["Vou assar essa batata com casca e tudo.", "A casca da sua batata abriu no forno. Ficou doce como mel."],
		"bagre":["Ai, bagre... O cheiro não sai do avental.", "Dei seu bagre ao Bento. Ele já estava batendo a massa."],
		"flor":["Essa flor vai marcar a página das contas.", "Abri o caderno e lá estava sua flor achatadinha, feita um sol."],
		"laranja":["Essa casca vai perfumar meu açúcar.", "O café ficou com um cheirinho da sua laranja. Quer sentir?"],
		"queijo_fresco":["Uma fatia no pão e pronto. Obrigada!", "Provei seu queijo com geleia. Acho que errei a dose de geleia."],
	},
	"bento":{
		"bolinho_bagre":["Bolinho de bagre! Até larguei a lixa.", "Seu bolinho era igual ao do meu pai. Só faltou a folha de embrulho."],
		"ensopado":["Já vou buscar minha colher de pau!", "Ontem, com seu ensopado, percebi que minha colher puxa pra esquerda."],
		"caldo_peixe":["Sinto esse caldo de longe. Muito obrigado!", "Dividi seu caldo com o Teo. Ele quis saber quem pegou a carpa."],
		"batata_doce":["Ah, batata-doce na brasa. Vai bem.", "Assei a batata que você me deu. Por dentro estava cor de ouro."],
		"tomate":["Tomate me dá azia. Agradeço a intenção.", "A Lúcia ficou com seu tomate. Com ela não tem desperdício."],
		"madeira":["Veio com um nó bonito. Já sei o que fazer.", "O nó daquela madeira virou o olho de um peixe. Falta a cauda."],
		"flor":["Vou desenhar essa flor antes que murche.", "Copiei as pétalas da sua flor em madeira. Uma a uma, com a goiva."],
		"queijo_fresco":["Obrigado. Vou estrear a tábua nova.", "O queijo acabou e a tábua já tem seu primeiro risco. Agora é minha."],
	}
}

const APRESENTACAO := {
	"teo":"Sou o Teo. Se a linha assobiar, é que tem peixe.",
	"lucia":"Sou a Lúcia. Nome novo eu anoto de lápis até acertar de ouvido.",
	"bento":"Bento, marceneiro. Pode falar alto. Passei a manhã batendo prego."
}

## As quatro fases de amizade mudam o que cada um conta sobre um objeto pessoal.
## Não pressupõem que o jogador ouviu a etapa anterior ou concluiu alguma obra.
const HISTORIAS := {
	"teo":{
		"desconhecido":["Escuta. Tem um passarinho que responde toda vez que assobio.", "Eu assobio pra espantar o sono. Não ri, tá?"],
		"conhecido":["Meu pai sabia assobiar com uma folha. Eu só consigo com os dedos.", "No cais me chamam de passarinho. Foi a Lúcia que começou."],
		"amigo":["Quando o barco do meu pai voltava, eu sabia pelo assobio.", "Tentei te chamar com o assobio do meu pai. Saiu uma nota só."],
		"proximo":["Quando escuto seus passos, esqueço o resto da música.", "Se ouvir três notas da margem, pode vir. A terceira é só pra você."],
	},
	"lucia":{
		"desconhecido":["Não dou conta de guardar tantos nomes. Meu caderno guarda.", "Trago um lápis atrás da orelha. Outro na mão. E ainda perco os dois."],
		"conhecido":["Na última folha do caderno eu desenho quem passa pela porta.", "O chapéu do Teo é fácil. Já o nariz do Bento, esse me dá trabalho."],
		"amigo":["Você aparece em três cantos do meu caderno. Só um deles é de contas.", "O Bento viu o desenho dele. Pediu menos nariz e mais cabelo."],
		"proximo":["Se um dia eu fechar a venda, vou ficar com a última folha de cada ano.", "Já sei desenhar seu rosto de memória. Os olhos, pelo menos."],
	},
	"bento":{
		"desconhecido":["No bolso esquerdo, pregos. No direito, uma roda sem eixo.", "Recolho até o menor retalho de madeira. Sempre serve pra alguma coisa."],
		"conhecido":["Tenho uma caixa só de rodas de carrinho. Todas de tamanhos diferentes.", "Meu primeiro carrinho só fazia curva. Ainda guardo duas rodas dele."],
		"amigo":["O Teo alinhou as rodas do meu carrinho com um pedaço de linha de pesca.", "Às vezes faço um brinquedo pra ver quanto tempo levo pra esquecer a hora."],
		"proximo":["O primeiro brinquedo que vendi foi pra minha mãe. Guardo a moeda.", "Sabe o carrinho que andava torto? Eu mesmo entortei de novo. Tinha graça."],
	}
}
const CLIMA := {
	"teo":{"sol":"De sol forte eu abaixo a aba até enxergar só a boia.", "chuva":"Cada gotinha parece uma fisgada. Preciso piscar menos.",
		"neve":"Quando neva ouço até o rangido da linha no carretel.", "nublado":"Com o céu cinza, a boia vermelha aparece de longe."},
	"lucia":{"sol":"Com esse sol, até o vidro de bala projeta bolinhas na parede.", "chuva":"Já deixei um pano na entrada. Dia de chuva traz metade da estrada.",
		"neve":"Neve no capacho e três chaleiras no fogo. Hoje ninguém tem pressa.", "nublado":"Esse céu me engana. Ainda há pouco achei que era hora de fechar."},
	"bento":{"sol":"Gosto de ver o pó dançar na réstia de sol. Até paro de lixar.", "chuva":"Uma gota no balde e duas na telha. Até dá pra marcar o passo.",
		"neve":"A neve apaga o barulho da rua. Aí ouço tudo o que range na oficina.", "nublado":"Nessa luz mansa fica mais fácil achar um risco na madeira."}
}
const NUVENS := {
	"teo":"Se o sol espiar por entre as nuvens, olha a cor da água.",
	"bento":"Uma nuvem parece um banco de três pernas. Sentar ali eu não sento.",
	"lucia":"Céu tampado assim e o Teo ainda carrega o chapéu. É de estimação."
}
const ESTACOES := {
	"teo":["Na primavera tiro pétalas da linha toda vez que recolho.", "Passo o verão de manga comprida. O sol reflete na água.",
		"No outono até folha seca me faz puxar a vara.", "No inverno aqueço o anzol na mão antes de atar a linha."],
	"lucia":["Na primavera tenho que separar as flores do troco.", "No verão meu café esfria de propósito.",
		"No outono anoto receitas no verso das contas.", "No inverno guardo a caneca entre as mãos até a última gota."],
	"bento":["Na primavera afio a plaina antes do café. A fila das cercas cresce.", "No verão, se eu sento à sombra, a tarde passa sem mim.",
		"Outono traz dois trabalhos. Juntar folha e achar o lápis embaixo.", "No inverno até os cabos das ferramentas pedem uma luva."]
}
const INTERIOR := {
	"teo":["Em casa eu desfaço os nós. Um de cada vez.", "Ainda estou tirando areia do bolso. Melhor nem sentar."],
	"lucia":["Desse lado do balcão ninguém repara que estou de chinelo.", "O sino da porta entrega quem entra. O Bento toca duas vezes."],
	"bento":["Se a bancada balançar, avise. Sou bom em consertar a dos outros.", "A serragem que cai no bolso acaba toda na minha cama."]
}
const RUA := {
	"teo":["Gosto de andar devagar. Até meus passos fazem menos barulho.", "Dou a volta por aqui só pra ver quem saiu de casa."],
	"lucia":["Meu passeio começa quando o último cliente vai embora.", "Quando saio da venda, a primeira coisa que faço é contar estrelas."],
	"bento":["Lá fora meu passo ainda vai no ritmo do martelo.", "Sempre reparo nas portas pelo caminho. Mania de ofício."]
}
const PONTOS_TEO := {
	Vector2i(65,9):["Fala baixo. Tem uma sombra rodeando minha linha.", "Sempre volto a esta margem. Conheço até o barulho das pedras."],
	Vector2i(58,21):["Aqui na praça dá pra escutar três conversas sem abrir a boca.", "O Bento mede a praça em passos. Eu, em comprimentos de linha."],
	Vector2i(93,27):["Olha a curva da água. Minha linha volta até mim.", "Na enseada prendo o chapéu com um fio. Já perdi dois."],
	Vector2i(108,10):["Na mata até a água tem cheiro de folha.", "O eco aqui me faz companhia. Não conta pra ninguém."],
	Vector2i(30,17):["Daqui eu escuto as rãs antes de enxergar a lagoa.", "Se eu ficar quieto, elas voltam a cantar. Espera só."]
}
const ANIVERSARIO := {
	"teo":"Hoje faço aniversário. Pedi ao Bento pra não cantar. Ele assobiou.",
	"bento":"Faço aniversário hoje. A Lúcia já perguntou quantos anéis tem o tronco.",
	"lucia":"Hoje eu faço anos. Risquei meu nome da escala de lavar os pratos."
}
const PAUSA := {
	"teo":"Se eu ficar quieto, pode continuar aqui. Gosto da companhia.",
	"bento":"Fiz uma colher tão funda que o Teo quis pôr um remo nela.",
	"lucia":"O Teo me ensinou um nó que não solta. Agora não consigo abrir o pacote."
}

## O índice histórico é salvo por morador. Não misturar avanços de dias e de
## conversas na mesma soma modular, pois na visita diária eles se anulavam.
const DESLOCAMENTO := {"teo":0, "lucia":5, "bento":9}

static func cotidiana(id: String, dados: Dictionary, nivel: String, rodada: int,
		estacao: int, clima: String, fora: bool, parada: Vector2i) -> String:
	var lugar: Array = RUA[id] if fora else INTERIOR[id]
	if id == "teo" and fora:
		lugar = PONTOS_TEO.get(parada, lugar)
	if rodada == 0 and nivel == "desconhecido":
		return APRESENTACAO[id]
	var passo: int = (rodada + DESLOCAMENTO[id]) % 12
	match passo:
		0, 5:
			return HISTORIAS[id][nivel][0 if passo == 0 else 1]
		1:
			return CLIMA[id].get(clima, NUVENS[id])
		2, 7, 10:
			return dados.falas[nivel][{2:0, 7:1, 10:2}[passo]]
		3, 8:
			return lugar[0 if passo == 3 else 1]
		4:
			return ESTACOES[id][estacao]
		6:
			return dados.falas_clima[clima][0] if dados.falas_clima.has(clima) else NUVENS[id]
		9:
			return dados.falas_estacao[estacao][0]
	return PAUSA[id]
