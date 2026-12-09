extends RefCounted
## MM17 | Núcleo candidato de configuração de NOVA carreira.
## Não altera automaticamente a FarmSim nem saves legados. Integrar ao fluxo
## Nova Fazenda após validar a economia com o jogo real.
const MODOS := {
	"historia": {"nome":"História","guiada":true},
	"vida_livre": {"nome":"Vida livre","guiada":false}
}
const DIFICULDADES := {
	"tranquilo":{"nome":"Tranquilo","ouro":350,"sementes":12,"min_por_segundo":4.0,"energia_pct":75,"venda_pct":110},
	"classico":{"nome":"Clássico","ouro":250,"sementes":12,"min_por_segundo":5.0,"energia_pct":100,"venda_pct":100},
	"desafio":{"nome":"Desafio","ouro":150,"sementes":8,"min_por_segundo":5.0,"energia_pct":115,"venda_pct":85}
}
static func criar(modo: String, dificuldade: String, pular_intro: bool = false) -> Dictionary:
	if not MODOS.has(modo) or not DIFICULDADES.has(dificuldade):
		return {}
	return {"modo":modo,"dificuldade":dificuldade,"pular_intro":pular_intro}

static func valido(cfg: Variant) -> bool:
	if not cfg is Dictionary or cfg.size() != 3:
		return false
	if not cfg.get("modo") is String or not cfg.get("dificuldade") is String or not cfg.get("pular_intro") is bool:
		return false
	return MODOS.has(cfg.modo) and DIFICULDADES.has(cfg.dificuldade)

static func inicio(cfg: Dictionary) -> Dictionary:
	if not valido(cfg):
		return {}
	var d: Dictionary = DIFICULDADES[cfg.dificuldade]
	return {"ouro":int(d.ouro),"inv":{"semente_nabo":int(d.sementes),"nabo":0,"ovo":0,"racao":0},"galinhas":0,"dia":1,"minuto":360.0}

static func minutos_por_segundo(cfg: Dictionary) -> float:
	return float(DIFICULDADES[cfg.dificuldade].min_por_segundo) if valido(cfg) else -1.0

static func custo_energia(cfg: Dictionary, base: int) -> int:
	if not valido(cfg) or base < 0:
		return -1
	return ceili(float(base)*float(DIFICULDADES[cfg.dificuldade].energia_pct)/100.0)

static func preco_venda(cfg: Dictionary, base: int) -> int:
	if not valido(cfg) or base < 0:
		return -1
	return 0 if base == 0 else maxi(1,floori(float(base)*float(DIFICULDADES[cfg.dificuldade].venda_pct)/100.0))

static func introducao(cfg: Dictionary) -> bool:
	return valido(cfg) and not bool(cfg.pular_intro)

static func historia_guiada(cfg: Dictionary) -> bool:
	return valido(cfg) and bool(MODOS[cfg.modo].guiada)
