extends RefCounted
## Constantes e definições do jogo (dados puros). Tile de 16 px (hipótese de piloto do contrato), mapa pequeno da fazenda.
const TILE: int = 16
const SAVE_VERSION: int = 9
## MM15-S: somente mapas com plantas revisadas escrevem v10; executáveis antigos
## recusam esse save em vez de interpretar coordenadas compactas como antigas.
const SAVE_VERSION_PLANTAS: int = 10
# MM17: somente carreiras configuradas escrevem v11; builds anteriores recusam
# em vez de perder silenciosamente modo e dificuldade.
const SAVE_VERSION_CARREIRA: int = 11
# MM17-H1: obras, recursos coletados, beneficiamento e silo (so quando usados); builds anteriores recusam em vez de perder a obra.
const SAVE_VERSION_OBRAS: int = 12
const SAVE_VERSION_AVATAR: int = 13            # somente avatar diferente do legado
const SAVE_VERSION_ESTOQUE: int = 14           # compras diárias de materiais em carreiras configuradas
const SAVE_VERSION_CRIAS: int = 15           # ração diária das crias em carreiras configuradas
const SAVE_VERSION_MANEJO: int = 16           # bem-estar e produção fixada dos zebus
const SAVE_VERSION_PROFISSOES: int = 17      # especializações escolhidas pelo jogador
const SAVE_VERSION_PREMIOS: int = 18
const SAVE_VERSION_QUALIDADE: int = 19
const SAVE_VERSION_BANCADAS: int = 20
const SAVE_VERSION_LOTES: int = 21
const SAVE_VERSION_HABITATS: int = 22
const DAY_START_MIN: int = 6 * 60
const DAY_END_MIN: int = 26 * 60            # 02:00: desmaia
const MIN_PER_SECOND: float = 0.5 * 10.0    # 1 s real = 5 min de jogo (dia ~ 2,7 min reais de 06h às 02h = 1200 min / 5 = 240 s)
const ENERGY_MAX: int = 100                 # energia base; o Vigor (melhorias) a aumenta ate energia_teto()
const CAN_CAPACITY: int = 16                 # base; melhorias do regador aumentam (ver MELHORIAS)
const AGUA_MAX: int = 48
## H1: machado/picareta/foice entram DEPOIS da mao: o indice salvo de saves antigos continua apontando para a mesma ferramenta.
const TOOLS: Array[String] = ["enxada", "regador", "sementes", "mao", "machado", "picareta", "foice"]
## Ferramentas de recurso: o que cada uma pode colher (nenhuma ataca; so toco de arvore ja caida, afloramento solto, capim que rebrota).
const FERRAMENTAS_RECURSO := {"machado": "toco", "picareta": "pedra_grande", "foice": "capim_alto"}
const ENERGY_COST := {"enxada": 4, "regador": 2, "sementes": 1, "mao": 0, "machado": 4, "picareta": 5, "foice": 2}
const SALAS_EXTRAS := ["mercearia", "teo", "oficina", "estufa", "celeiro", "tinturaria", "secagem", "trancado", "remendos", "padaria", "moinho", "apiario", "cura", "estufim", "entreposto", "aviario", "farol"]    # MM12-1: ids de salas alem da casa (validacao de save; os dados vem de farm_layout.json -> salas)
const DIRS := {"baixo": Vector2i(0, 1), "cima": Vector2i(0, -1), "esq": Vector2i(-1, 0), "dir": Vector2i(1, 0)}
## culturas: dias para amadurecer (estágios 0..dias), preço de venda, preço da semente
## estacoes: indices em ESTACOES onde a cultura pode ser plantada; ao virar para uma estacao fora da lista as plantas morrem (geada/calor).
## O grão comum de 8 px cabe sob a mira. Milho, mandioca e abóbora já têm
## folhas no quadro próprio 0, reservado ao primeiro crescimento efetivo.
const CROPS := {
	"nabo": {"nome": "Nabo", "dias": 4, "venda": 40, "semente": 20, "item": "nabo", "semente_item": "semente_nabo", "estacoes": [0, 1, 2], "arte": [0, 1, 2, 3]},
	"tomate": {"nome": "Tomate", "dias": 6, "venda": 85, "semente": 38, "item": "tomate", "semente_item": "semente_tomate", "estacoes": [1, 2], "arte": [0, 2, 2, 3]},   # tomate: sem arte aprovada do 2o estagio (rejeitada): reaproveita o 3o
	"milho": {"nome": "Milho", "dias": 6, "venda": 70, "semente": 28, "item": "milho", "semente_item": "semente_milho", "estacoes": [0, 1], "arte": ["nabo_0", 0, 2, 3]},          # MM13 (arte F cultura_milho_*): cultura ALTA de primavera/verao
	"mandioca": {"nome": "Mandioca", "dias": 6, "venda": 95, "semente": 40, "item": "mandioca", "semente_item": "semente_mandioca", "estacoes": [0, 1, 2], "arte": ["nabo_0", 0, 2, 3]},   # MM17 (arte H1 cultura_mandioca_*): raiz de ciclo medio, resiste a tres estacoes
	"batata_doce": {"nome": "Batata-doce", "dias": 5, "venda": 110, "semente": 45, "item": "batata_doce", "semente_item": "semente_batata_doce", "estacoes": [0, 2], "arte": ["nabo_0", "nabo_1", 5, 6]},   # MM17 (arte H1 cultura_batata_doce_5/6, refeitas apos rejeicao da serie 0-3): broto generico do nabo nos 2 primeiros estagios; raiz doce de primavera/outono, fecha o hiato do verao
	"abobora": {"nome": "Abóbora", "dias": 8, "venda": 150, "semente": 55, "item": "abobora", "semente_item": "semente_abobora", "estacoes": [2], "arte": ["nabo_0", 0, 2, 3]},   # MM13 (arte F cultura_abobora_*): cultura de outono, ciclo longo
}
## Estagio visual (0..3): a arte "madura" so aparece quando a planta pode ser colhida (idade >= dias).
static func estagio_visual(idade: int, dias: int) -> int:
	if idade >= dias:
		return 3
	# Só o plantio recém-feito usa a semente. A primeira noite de
	# crescimento efetivo revela o broto também no editor e na estufa.
	if idade <= 0:
		return 0
	return clampi(idade * 3 / maxi(dias, 1), 1, 2)

## MM17: caminho da arte de um estagio. Entrada int = quadro proprio da cultura (cultura_<id>_<n>); String = quadro de outra
## cultura ("nabo_0"), usado pelo broto generico quando a cultura nao tem broto proprio aprovado (ex.: batata-doce).
static func arte_estagio(cu: String, visual: int) -> String:
	var q: Variant = CROPS[cu].arte[visual]
	if q is String:
		return "sprites/cultura_" + String(q)
	return "sprites/cultura_%s_%d" % [cu, int(q)]

const DIAS_ESTACAO: int = 28
const ESTACOES: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
const SEMANA: Array[String] = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]
const CLIMAS: Array[String] = ["sol", "nublado", "chuva", "neve"]
## pesos (%) por estacao, na ordem de CLIMAS. Neve so no inverno; chuva rega o canteiro sozinha.
const PESOS_CLIMA := [[55, 15, 30, 0], [70, 10, 20, 0], [45, 25, 30, 0], [35, 30, 0, 35]]
## MM16-E | Aberturas de carreira. O padrao de FarmSim.new() e `classico` (baseline que todos os saves e testes antigos assumem);
## so uma NOVA carreira escolhe outro perfil (FarmSim.nova_carreira). Valores candidatos, validados por simulacao (inicio_sim.gd) e pendentes de revisao do Yan.
const INICIOS := {
	"classico": {"rotulo": "Herança clássica", "ouro": 100, "sementes": 12, "racao": 6, "galinhas": 2},
	"recuperacao": {"rotulo": "Propriedade em recuperação", "ouro": 250, "sementes": 12, "racao": 0, "galinhas": 0},
	"recuperacao_folgada": {"rotulo": "Recuperação com folga", "ouro": 300, "sementes": 12, "racao": 0, "galinhas": 0},
}
## Abertura de NOVAS carreiras (candidato A = recuperacao; saves existentes nunca mudam). Revisao do Yan pendente.
const INICIO_NOVA_CARREIRA: String = "recuperacao"
const RACAO_POR_GALINHA: int = 1
const VAGAS_GALINHEIRO_BASE: int = 4
const VAGAS_GALINHEIRO_MAX: int = 8
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte (nao ha loja: sem arte de loja).
const CATALOGO := [
	{"id": "semente_nabo", "rotulo": "Sementes de nabo x5", "preco": 90, "qtd": 5},
	{"id": "semente_tomate", "rotulo": "Sementes de tomate x5", "preco": 190, "qtd": 5},
	{"id": "semente_milho", "rotulo": "Sementes de milho x5", "preco": 140, "qtd": 5},
	{"id": "semente_abobora", "rotulo": "Sementes de abóbora x5", "preco": 275, "qtd": 5},
	{"id": "semente_mandioca", "rotulo": "Sementes de mandioca x5", "preco": 200, "qtd": 5},
	{"id": "semente_batata_doce", "rotulo": "Sementes de batata-doce x5", "preco": 225, "qtd": 5},
	{"id": "racao", "rotulo": "Ração x6", "preco": 24, "qtd": 6},
	{"id": "galinha", "rotulo": "Galinha", "preco": 300, "qtd": 1},
	{"id": "zebu", "rotulo": "Zebu leiteiro (precisa de baia no celeiro)", "preco": 1100, "qtd": 1},
	{"id": "ampliacao", "rotulo": "Ampliar galinheiro (+2 vagas)", "preco": 600, "qtd": 1},
	{"id": "madeira", "rotulo": "Madeira serrada x4", "preco": 72, "qtd": 4},
	{"id": "pedra", "rotulo": "Pedra de cantaria x3", "preco": 84, "qtd": 3},
]
## Feiras sazonais (uma por estacao, dia fixo do calendario): na caixa de remessa o mercado paga `bonus` % a mais pelas categorias (`tipo` de ITENS) premiadas. Sem arte nova.
const FEIRAS := [
	{"id": "sementes", "nome": "Feira das Sementes", "estacao": 0, "dia": 13, "bonus": 25, "tipos": ["cultura", "coleta"], "premia": "culturas e flores",
		"evento": {"abre": 600, "fecha": 1020, "praca": [57, 21], "ambientacao": {"bandeirolas": "verde", "musica": "feira_primavera"},
			"barracas": [{"dono": "teo", "vende": "peixe", "fala": "Peixe fresco do dia. A lagoa acordou generosa."}],
			"concurso": {"id": "cesta", "rotulo": "Concurso da Cesta Bonita", "tipos": ["cultura", "coleta"], "premios": [300, 150, 75], "rivais": ["teo", "vila"]}}},
	{"id": "pesca", "nome": "Festa da Pescaria", "estacao": 1, "dia": 14, "bonus": 25, "tipos": ["peixe"], "premia": "peixes",
		"evento": {"abre": 600, "fecha": 1080, "praca": [57, 21], "ambientacao": {"bandeirolas": "azul", "musica": "feira_verao"},
			"barracas": [{"dono": "teo", "vende": "peixe", "fala": "Hoje a lagoa é de todo mundo. Até eu falo mais."}],
			"concurso": {"id": "maior_peixe", "rotulo": "Concurso do Maior Peixe", "tipos": ["peixe"], "premios": [400, 200, 100], "rivais": ["teo", "vila"]}}},
	{"id": "colheita", "nome": "Feira da Colheita", "estacao": 2, "dia": 15, "bonus": 30, "tipos": ["cultura", "prato"], "premia": "culturas e pratos",
		"evento": {"abre": 600, "fecha": 1020, "praca": [57, 21], "ambientacao": {"bandeirolas": "laranja", "musica": "feira_outono"},
			"barracas": [{"dono": "teo", "vende": "peixe", "fala": "No outono a carpa engorda. Levei as melhores."}],
			"concurso": {"id": "prato", "rotulo": "Concurso do Prato da Colheita", "tipos": ["prato", "cultura"], "premios": [450, 225, 110], "rivais": ["teo", "vila"]}}},
	{"id": "inverno", "nome": "Mercado de Inverno", "estacao": 3, "dia": 12, "bonus": 25, "tipos": ["prato", "animal"], "premia": "pratos e ovos",
		"evento": {"abre": 660, "fecha": 960, "praca": [57, 21], "ambientacao": {"bandeirolas": "branca", "musica": "feira_inverno"},
			"barracas": [{"dono": "teo", "vende": "peixe", "fala": "Só a truta aguenta o frio. Trouxe as que sobraram."}],
			"concurso": {"id": "caldo", "rotulo": "Concurso do Caldo Quente", "tipos": ["prato", "animal"], "premios": [350, 175, 90], "rivais": ["teo", "vila"]}}},
]
static func feira_em(est: int, dia_est: int) -> Dictionary:
	for f in FEIRAS:
		if int(f.estacao) == est and int(f.dia) == dia_est:
			return f
	return {}
const EGG_PRICE: int = 12
const POND_CELLS_NOTE: String = "agua: refil do regador quando de frente para a agua"

## ---- itens, perícias, receitas, pesca (MM03). venda 0 = nao vendavel; comer = energia restaurada.
const ITENS := {
	"semente_nabo": {"nome": "Semente de nabo", "tipo": "semente"},
	"semente_tomate": {"nome": "Semente de tomate", "tipo": "semente"},
	"semente_milho": {"nome": "Semente de milho", "tipo": "semente"},
	"semente_abobora": {"nome": "Semente de abóbora", "tipo": "semente"},
	"semente_mandioca": {"nome": "Semente de mandioca", "tipo": "semente"},
	"semente_batata_doce": {"nome": "Semente de batata-doce", "tipo": "semente"},
	"racao": {"nome": "Ração", "tipo": "racao"},
	"nabo": {"nome": "Nabo", "tipo": "cultura", "venda": 40, "comer": 12},
	"tomate": {"nome": "Tomate", "tipo": "cultura", "venda": 85, "comer": 15},
	"milho": {"nome": "Milho", "tipo": "cultura", "venda": 70, "comer": 16},
	"abobora": {"nome": "Abóbora", "tipo": "cultura", "venda": 150, "comer": 22},
	"mandioca": {"nome": "Mandioca", "tipo": "cultura", "venda": 95, "comer": 18},
	"batata_doce": {"nome": "Batata-doce", "tipo": "cultura", "venda": 110, "comer": 20},
	"ovo": {"nome": "Ovo", "tipo": "animal", "venda": 12, "comer": 6},
	"leite": {"nome": "Leite de zebu", "tipo": "animal", "venda": 70, "comer": 14},   # MM17-H1: ordenha do zebu do celeiro
	"flor": {"nome": "Flor silvestre", "tipo": "coleta", "venda": 18},
	"aloe": {"nome": "Folha de aloé", "tipo": "coleta", "venda": 26},                       # MM21: Mata dos Baobas (rebrota 7 dias); unico item novo: o catalogo inteiro cabe na mochila 12x3 sem paginas (teste economy)
	"laranja": {"nome": "Laranja", "tipo": "coleta", "venda": 30, "comer": 14},   # MM13: fruta do pomar (safra verao/outono)
	"carpa": {"nome": "Carpa", "tipo": "peixe", "venda": 28, "comer": 10},
	"truta": {"nome": "Truta", "tipo": "peixe", "venda": 45, "comer": 14},
	"bagre": {"nome": "Bagre", "tipo": "peixe", "venda": 18, "comer": 8},
	"omelete": {"nome": "Omelete", "tipo": "prato", "venda": 22, "comer": 35},
	"ensopado": {"nome": "Ensopado de nabo", "tipo": "prato", "venda": 82, "comer": 55},
	"salada": {"nome": "Salada de flores", "tipo": "prato", "venda": 70, "comer": 30},
	"truta_ervas": {"nome": "Truta com ervas", "tipo": "prato", "venda": 56, "comer": 50},
	"caldo_peixe": {"nome": "Caldo de peixe", "tipo": "prato", "venda": 60, "comer": 40},
	"bolinho_bagre": {"nome": "Bolinho de bagre", "tipo": "prato", "venda": 27, "comer": 32},
	"sopa_tomate": {"nome": "Sopa de tomate", "tipo": "prato", "venda": 200, "comer": 60},
	"molho_peixe": {"nome": "Truta ao molho", "tipo": "prato", "venda": 115, "comer": 58},
	"adubo": {"nome": "Adubo", "tipo": "insumo"},
	"madeira": {"nome": "Madeira", "tipo": "material"},      # MM17-H1: galhadas da propriedade (rebrotam) ou serrada no Bento; sem venda
	"pedra": {"nome": "Pedra", "tipo": "material"},          # MM17-H1: pedras soltas do terreno (removidas para sempre) ou cantaria do Bento; sem venda
	"farinha": {"nome": "Farinha de mandioca", "tipo": "processado", "venda": 190},   # MM17-H1: Casa de Beneficiamento (ver data/projetos_propriedade.json)
	"favo_serra": {"nome":"Favo de urze","tipo":"coleta","venda":28},
	"muda_salina": {"nome":"Muda de salicórnia","tipo":"coleta","venda":48},
	"vagem_verde": {"nome":"Vagem verde","tipo":"coleta","venda":14},
	"baunilha": {"nome":"Baunilha curada","tipo":"processado","venda":70},
	"broa_flor": {"nome":"Broa de baunilha","tipo":"processado","venda":375},
	"mel_serra": {"nome":"Mel de urze","tipo":"processado","venda":92},
	"salicornia": {"nome":"Salicórnia","tipo":"coleta","venda":26},
	"broa": {"nome": "Broa de milho", "tipo": "prato", "venda": 360, "comer": 48},
	"fuba": {"nome": "Fubá de milho", "tipo": "processado", "venda": 150},
	"achard": {"nome": "Achard de tomate", "tipo": "processado", "venda": 170},
	"queijo_fresco": {"nome": "Queijo fresco", "tipo": "processado", "venda": 185},
}
## Pratos: valor base <= venda dos ingredientes; feiras permitem oportunidade sazonal limitada (MM09-A).
const RECEITAS := [
	{"id": "omelete", "rotulo": "Omelete", "ing": {"ovo": 2}},
	{"id": "ensopado", "rotulo": "Ensopado de nabo", "ing": {"nabo": 2, "ovo": 1}},
	{"id": "salada", "rotulo": "Salada de flores", "ing": {"flor": 3, "nabo": 1}},
	{"id": "truta_ervas", "rotulo": "Truta com ervas", "ing": {"truta": 1, "flor": 1}},
	{"id": "caldo_peixe", "rotulo": "Caldo de peixe", "ing": {"carpa": 1, "nabo": 1}},
	{"id": "bolinho_bagre", "rotulo": "Bolinho de bagre", "ing": {"bagre": 1, "ovo": 1}},
	{"id": "sopa_tomate", "rotulo": "Sopa de tomate", "ing": {"tomate": 2, "nabo": 1}},
	{"id": "molho_peixe", "rotulo": "Truta ao molho", "ing": {"truta": 1, "tomate": 1}},
	# fabricacao (bancada): insumos, sem XP de culinaria. qtd = unidades produzidas.
	{"id": "racao", "rotulo": "Ração caseira", "ing": {"nabo": 1, "flor": 1}, "cat": "fabricar", "qtd": 5},
	{"id": "adubo", "rotulo": "Adubo", "ing": {"flor": 2, "ovo": 1}, "cat": "fabricar", "qtd": 2},
]
const PERICIAS: Array[String] = ["agricultura", "pesca", "coleta", "culinaria"]
const XP_NIVEL: Array[int] = [0, 15, 40, 80, 140, 220, 320, 450, 600, 800, 1000]   # limiar do nivel i
const FLOR_REBROTA_DIAS: int = 3
const FRUTA_REBROTA_DIAS: int = 4          # MM13: pomar - dias ate a arvore frutificar de novo apos a colheita
const FRUTA_ESTACOES: Array = [1, 2]       # frutifica no verao e no outono (nunca na primavera de flor nem no inverno)
const PESCA_CUSTO: int = 2
const PESCA_LIMITE_DIA: int = 6            # a lagoa tem peixes limitados: repoe ao dormir (ecologia; evita pesca dominar a economia)
## pesos por estacao: carpa, truta, bagre
const PESCA_PESOS := [[50, 20, 30], [40, 10, 50], [40, 40, 20], [30, 70, 0]]
const FELICIDADE_MAX: int = 10
const DIAS_CHOCAR: int = 4
const DIAS_PINTO: int = 5

## ---- melhorias de ferramentas (MM04): compradas no catalogo da estrada, valem na manha seguinte. Degrau 0 = ferramenta inicial.
const MELHORIAS := {
	"regador": {"nome": "Regador", "niveis": [
		{"cap": 16, "nome": "Regador de lata"},
		{"cap": 24, "nome": "Regador de cobre", "preco": 350},
		{"cap": 36, "nome": "Regador de aço", "preco": 900, "pericia": "agricultura", "nivel": 3},
		{"cap": 48, "nome": "Regador de latão", "preco": 6000, "pericia": "agricultura", "nivel": 7}]},
	"enxada": {"nome": "Enxada", "niveis": [
		{"reducao": 0, "nome": "Enxada de madeira"},
		{"reducao": 1, "nome": "Enxada reforçada", "preco": 400},
		{"reducao": 2, "nome": "Enxada de aço", "preco": 1000, "pericia": "agricultura", "nivel": 4},
		{"reducao": 3, "nome": "Enxada temperada", "preco": 7000, "pericia": "agricultura", "nivel": 8}]},
	"vara": {"nome": "Vara de pescar", "niveis": [
		{"bonus": 0, "nome": "Vara simples"},
		{"bonus": 1, "nome": "Vara de bambu", "preco": 300},
		{"bonus": 2, "nome": "Vara de fibra", "preco": 800, "pericia": "pesca", "nivel": 3},
		{"bonus": 3, "nome": "Vara de carbono", "preco": 5500, "pericia": "pesca", "nivel": 7}]},
	# reformas da casa (MM05): sumidouro de ouro de longo prazo com efeito real. sono = % de energia ao dormir tarde.
	"casa": {"nome": "Casa", "niveis": [
		{"sono": 50, "nome": "Cama de palha"},
		{"sono": 70, "nome": "Colchão novo", "preco": 700},
		{"sono": 85, "nome": "Quarto reformado", "preco": 1800, "pericia": "agricultura", "nivel": 3},
		{"sono": 100, "nome": "Casa ampliada", "preco": 9000, "pericia": "agricultura", "nivel": 6}]},
	# roca do leste (MM06): amplia a propriedade. Cada degrau libera 10 canteiros (5x2) a leste da trilha da porteira; vale na manha seguinte.
	"roca": {"nome": "Roça", "niveis": [
		{"extra": 0, "nome": "Roça inicial"},
		{"extra": 10, "nome": "Roça do leste", "preco": 800, "pericia": "agricultura", "nivel": 2},
		{"extra": 20, "nome": "Roça do leste ampliada", "preco": 2400, "pericia": "agricultura", "nivel": 5}]},
	# vigor: energia maxima. descanso e rotina de quem cuida da propria saude (sumidouro com efeito no ritmo do dia).
	"vigor": {"nome": "Vigor", "niveis": [
		{"max": 100, "nome": "Fôlego comum"},
		{"max": 120, "nome": "Rede no alpendre", "preco": 2500},
		{"max": 140, "nome": "Banho quente", "preco": 6000, "pericia": "coleta", "nivel": 4},
		{"max": 170, "nome": "Rotina de descanso", "preco": 30000, "pericia": "agricultura", "nivel": 8}]},
	# lagoa: manejo (viveiro) aumenta o limite diario de lancamentos sem esgotar o estoque (ecologia).
	"lagoa": {"nome": "Lagoa", "niveis": [
		{"limite": 6, "nome": "Lagoa selvagem"},
		{"limite": 8, "nome": "Viveiro pequeno", "preco": 1500, "pericia": "pesca", "nivel": 3},
		{"limite": 10, "nome": "Viveiro com tanque", "preco": 4000, "pericia": "pesca", "nivel": 6},
		{"limite": 12, "nome": "Piscicultura", "preco": 18000, "pericia": "pesca", "nivel": 9}]},
	# irrigacao: reservatorio abastecido pelo jogador, area localizada, limite diario.
	"irrigacao": {"nome": "Irrigação", "niveis": [
		{"cap": 0, "raio": 0, "limite": 0, "nome": "Rega manual"},
		{"cap": 24, "raio": 1, "limite": 8, "nome": "Rede de gotejo", "preco": 1800, "pericia": "agricultura", "nivel": 3},
		{"cap": 60, "raio": 2, "limite": 20, "nome": "Rede ampliada", "preco": 5500, "pericia": "agricultura", "nivel": 6}]},
	# prato = % extra de energia dos pratos; extra = unidades a mais ao fabricar insumos na bancada.
	"cozinha": {"nome": "Cozinha", "niveis": [
		{"prato": 0, "extra": 0, "nome": "Fogão simples"},
		{"prato": 10, "extra": 0, "nome": "Bancada de pedra", "preco": 900, "pericia": "culinaria", "nivel": 2},
		{"prato": 20, "extra": 1, "nome": "Cozinha completa", "preco": 5000, "pericia": "culinaria", "nivel": 5}]},
	# H1: ferramentas de recurso (sem combate). reducao = energia a menos por golpe; extra = unidades a mais por coleta. Servico fisico do Bento.
	"machado": {"nome": "Machado", "niveis": [
		{"reducao": 0, "extra": 0, "nome": "Machado de mão"},
		{"reducao": 1, "extra": 0, "nome": "Machado afiado", "preco": 300, "pericia": "coleta", "nivel": 2},
		{"reducao": 2, "extra": 1, "nome": "Machado de aço", "preco": 900, "pericia": "coleta", "nivel": 5}]},
	"picareta": {"nome": "Picareta", "niveis": [
		{"reducao": 0, "extra": 0, "nome": "Picareta de ferro velho"},
		{"reducao": 1, "extra": 0, "nome": "Picareta reforçada", "preco": 350, "pericia": "coleta", "nivel": 2},
		{"reducao": 2, "extra": 1, "nome": "Picareta de aço", "preco": 1000, "pericia": "coleta", "nivel": 5}]},
	"foice": {"nome": "Foice", "niveis": [
		{"reducao": 0, "extra": 0, "nome": "Foice de mão"},
		{"reducao": 1, "extra": 0, "nome": "Foice amolada", "preco": 250, "pericia": "coleta", "nivel": 1},
		{"reducao": 1, "extra": 1, "nome": "Foice de aço", "preco": 700, "pericia": "coleta", "nivel": 4}]},
}

## Maior energia possivel (topo do Vigor): teto de validacao de saves.
static func energia_teto() -> int:
	return int(MELHORIAS.vigor.niveis[MELHORIAS.vigor.niveis.size() - 1].max)

## Maior limite diario de pesca possivel (topo do manejo da lagoa).
static func pesca_teto() -> int:
	return int(MELHORIAS.lagoa.niveis[MELHORIAS.lagoa.niveis.size() - 1].limite)

## Pedidos semanais do Teo (MM05): item, quantidade, estacoes validas e perícia minima. Recompensa = valor de venda x 1,4 + amizade.
const PEDIDOS := [
	{"item": "nabo", "qtd": 4, "estacoes": [0, 1, 2]},
	{"item": "tomate", "qtd": 3, "estacoes": [1, 2]},
	{"item": "milho", "qtd": 3, "estacoes": [0, 1]},
	{"item": "abobora", "qtd": 2, "estacoes": [2]},
	{"item": "mandioca", "qtd": 3, "estacoes": [0, 1, 2]},
	{"item": "batata_doce", "qtd": 3, "estacoes": [0, 2]},
	{"item": "laranja", "qtd": 4, "estacoes": [1, 2]},
	{"item": "ovo", "qtd": 5},
	{"item": "flor", "qtd": 4},
	{"item": "carpa", "qtd": 2, "pericia": ["pesca", 1]},
	{"item": "truta", "qtd": 1, "pericia": ["pesca", 3]},
	{"item": "bagre", "qtd": 2, "estacoes": [0, 1, 2], "pericia": ["pesca", 1]},
	{"item": "omelete", "qtd": 2, "pericia": ["culinaria", 1]},
	{"item": "ensopado", "qtd": 1, "pericia": ["culinaria", 2]},
	{"item": "sopa_tomate", "qtd": 1, "estacoes": [1, 2], "pericia": ["culinaria", 2]},
	{"item": "caldo_peixe", "qtd": 1, "pericia": ["culinaria", 3]},
]
const PEDIDO_PRAZO_DIAS: int = 6
const PEDIDO_AMIZADE: int = 40
const PEDIDO_BONUS: float = 1.4
