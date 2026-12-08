extends RefCounted
## Constantes e definições do jogo (dados puros). Tile de 16 px (hipótese de piloto do contrato), mapa pequeno da fazenda.
const TILE: int = 16
const SAVE_VERSION: int = 1
const DAY_START_MIN: int = 6 * 60
const DAY_END_MIN: int = 26 * 60            # 02:00: desmaia
const MIN_PER_SECOND: float = 0.5 * 10.0    # 1 s real = 5 min de jogo (dia ~ 2,7 min reais de 06h às 02h = 1200 min / 5 = 240 s)
const ENERGY_MAX: int = 100
const CAN_CAPACITY: int = 16
const TOOLS: Array[String] = ["enxada", "regador", "sementes", "mao"]
const ENERGY_COST := {"enxada": 4, "regador": 2, "sementes": 1, "mao": 0}
const DIRS := {"baixo": Vector2i(0, 1), "cima": Vector2i(0, -1), "esq": Vector2i(-1, 0), "dir": Vector2i(1, 0)}
## culturas: dias para amadurecer (estágios 0..dias), preço de venda, preço da semente
const CROPS := {"nabo": {"dias": 4, "venda": 40, "semente": 20, "item": "nabo", "semente_item": "semente_nabo"}}
const EGG_PRICE: int = 12
const POND_CELLS_NOTE: String = "agua: refil do regador quando de frente para a agua"
