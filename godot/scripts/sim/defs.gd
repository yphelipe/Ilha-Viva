extends RefCounted
## Constantes e definições do jogo (dados puros). Tile de 16 px (hipótese de piloto do contrato), mapa pequeno da fazenda.
const TILE: int = 16
const SAVE_VERSION: int = 2
const DAY_START_MIN: int = 6 * 60
const DAY_END_MIN: int = 26 * 60            # 02:00: desmaia
const MIN_PER_SECOND: float = 0.5 * 10.0    # 1 s real = 5 min de jogo (dia ~ 2,7 min reais de 06h às 02h = 1200 min / 5 = 240 s)
const ENERGY_MAX: int = 100
const CAN_CAPACITY: int = 16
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
