extends RefCounted
## Constantes e definições do jogo (dados puros). Tile de 16 px (hipótese de piloto do contrato), mapa pequeno da fazenda.
const TILE: int = 16
const SAVE_VERSION: int = 5
const DAY_START_MIN: int = 6 * 60
const DAY_END_MIN: int = 26 * 60            # 02:00: desmaia
const MIN_PER_SECOND: float = 0.5 * 10.0    # 1 s real = 5 min de jogo (dia ~ 2,7 min reais de 06h às 02h = 1200 min / 5 = 240 s)
const ENERGY_MAX: int = 100
const CAN_CAPACITY: int = 16                 # base; melhorias do regador aumentam (ver MELHORIAS)
const AGUA_MAX: int = 36
const TOOLS: Array[String] = ["enxada", "regador", "sementes", "mao"]
const ENERGY_COST := {"enxada": 4, "regador": 2, "sementes": 1, "mao": 0}
const DIRS := {"baixo": Vector2i(0, 1), "cima": Vector2i(0, -1), "esq": Vector2i(-1, 0), "dir": Vector2i(1, 0)}
## culturas: dias para amadurecer (estágios 0..dias), preço de venda, preço da semente
## estacoes: indices em ESTACOES onde a cultura pode ser plantada; ao virar para uma estacao fora da lista as plantas morrem (geada/calor).
const CROPS := {"nabo": {"dias": 4, "venda": 40, "semente": 20, "item": "nabo", "semente_item": "semente_nabo", "estacoes": [0, 1, 2]}}
const DIAS_ESTACAO: int = 28
const ESTACOES: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
const SEMANA: Array[String] = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]
const CLIMAS: Array[String] = ["sol", "nublado", "chuva", "neve"]
## pesos (%) por estacao, na ordem de CLIMAS. Neve so no inverno; chuva rega o canteiro sozinha.
const PESOS_CLIMA := [[55, 15, 30, 0], [70, 10, 20, 0], [45, 25, 30, 0], [35, 30, 0, 35]]
const RACAO_POR_GALINHA: int = 1
const VAGAS_GALINHEIRO_BASE: int = 4
const VAGAS_GALINHEIRO_MAX: int = 8
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte (nao ha loja: sem arte de loja).
const CATALOGO := [
	{"id": "semente_nabo", "rotulo": "Sementes de nabo x5", "preco": 90, "qtd": 5},
	{"id": "racao", "rotulo": "Ração x6", "preco": 24, "qtd": 6},
	{"id": "galinha", "rotulo": "Galinha", "preco": 300, "qtd": 1},
	{"id": "ampliacao", "rotulo": "Ampliar galinheiro (+2 vagas)", "preco": 600, "qtd": 1},
]
const EGG_PRICE: int = 12
const POND_CELLS_NOTE: String = "agua: refil do regador quando de frente para a agua"

## ---- itens, perícias, receitas, pesca (MM03). venda 0 = nao vendavel; comer = energia restaurada.
const ITENS := {
	"semente_nabo": {"nome": "Semente de nabo", "tipo": "semente"},
	"racao": {"nome": "Ração", "tipo": "racao"},
	"nabo": {"nome": "Nabo", "tipo": "cultura", "venda": 40, "comer": 12},
	"ovo": {"nome": "Ovo", "tipo": "animal", "venda": 12, "comer": 6},
	"flor": {"nome": "Flor silvestre", "tipo": "coleta", "venda": 18},
	"carpa": {"nome": "Carpa", "tipo": "peixe", "venda": 28, "comer": 10},
	"truta": {"nome": "Truta", "tipo": "peixe", "venda": 45, "comer": 14},
	"bagre": {"nome": "Bagre", "tipo": "peixe", "venda": 18, "comer": 8},
	"omelete": {"nome": "Omelete", "tipo": "prato", "venda": 50, "comer": 35},
	"ensopado": {"nome": "Ensopado de nabo", "tipo": "prato", "venda": 110, "comer": 55},
	"salada": {"nome": "Salada de flores", "tipo": "prato", "venda": 70, "comer": 30},
	"truta_ervas": {"nome": "Truta com ervas", "tipo": "prato", "venda": 130, "comer": 50},
	"caldo_peixe": {"nome": "Caldo de peixe", "tipo": "prato", "venda": 95, "comer": 40},
	"bolinho_bagre": {"nome": "Bolinho de bagre", "tipo": "prato", "venda": 70, "comer": 32},
	"adubo": {"nome": "Adubo", "tipo": "insumo"},
}
const RECEITAS := [
	{"id": "omelete", "rotulo": "Omelete", "ing": {"ovo": 2}},
	{"id": "ensopado", "rotulo": "Ensopado de nabo", "ing": {"nabo": 2, "ovo": 1}},
	{"id": "salada", "rotulo": "Salada de flores", "ing": {"flor": 3, "nabo": 1}},
	{"id": "truta_ervas", "rotulo": "Truta com ervas", "ing": {"truta": 1, "flor": 1}},
	{"id": "caldo_peixe", "rotulo": "Caldo de peixe", "ing": {"carpa": 1, "nabo": 1}},
	{"id": "bolinho_bagre", "rotulo": "Bolinho de bagre", "ing": {"bagre": 1, "ovo": 1}},
	# fabricacao (bancada): insumos, sem XP de culinaria. qtd = unidades produzidas.
	{"id": "racao", "rotulo": "Ração caseira", "ing": {"nabo": 1, "flor": 1}, "cat": "fabricar", "qtd": 5},
	{"id": "adubo", "rotulo": "Adubo", "ing": {"flor": 2, "ovo": 1}, "cat": "fabricar", "qtd": 2},
]
const PERICIAS: Array[String] = ["agricultura", "pesca", "coleta", "culinaria"]
const XP_NIVEL: Array[int] = [0, 15, 40, 80, 140, 220, 320, 450, 600, 800, 1000]   # limiar do nivel i
const FLOR_REBROTA_DIAS: int = 3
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
		{"cap": 36, "nome": "Regador de aço", "preco": 900, "pericia": "agricultura", "nivel": 3}]},
	"enxada": {"nome": "Enxada", "niveis": [
		{"reducao": 0, "nome": "Enxada de madeira"},
		{"reducao": 1, "nome": "Enxada reforçada", "preco": 400},
		{"reducao": 2, "nome": "Enxada de aço", "preco": 1000, "pericia": "agricultura", "nivel": 4}]},
	"vara": {"nome": "Vara de pescar", "niveis": [
		{"bonus": 0, "nome": "Vara simples"},
		{"bonus": 1, "nome": "Vara de bambu", "preco": 300},
		{"bonus": 2, "nome": "Vara de fibra", "preco": 800, "pericia": "pesca", "nivel": 3}]},
	# reformas da casa (MM05): sumidouro de ouro de longo prazo com efeito real. sono = % de energia ao dormir tarde.
	"casa": {"nome": "Casa", "niveis": [
		{"sono": 50, "nome": "Cama de palha"},
		{"sono": 70, "nome": "Colchão novo", "preco": 700},
		{"sono": 85, "nome": "Quarto reformado", "preco": 1800, "pericia": "agricultura", "nivel": 3},
		{"sono": 100, "nome": "Casa ampliada", "preco": 4200, "pericia": "agricultura", "nivel": 6}]},
	# prato = % extra de energia dos pratos; extra = unidades a mais ao fabricar insumos na bancada.
	"cozinha": {"nome": "Cozinha", "niveis": [
		{"prato": 0, "extra": 0, "nome": "Fogão simples"},
		{"prato": 10, "extra": 0, "nome": "Bancada de pedra", "preco": 900, "pericia": "culinaria", "nivel": 2},
		{"prato": 20, "extra": 1, "nome": "Cozinha completa", "preco": 2200, "pericia": "culinaria", "nivel": 5}]},
}
