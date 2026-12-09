extends RefCounted
## Estoque implicito junto ao galinheiro. Unidades e duracao sao abstracoes de gameplay.
const CAP: int = 12
const CUSTO: int = 3
const NOITES: int = 3
const RENDIMENTO: int = 2

static func novo() -> Dictionary:
	return {"cama": 0, "residuos": 0, "noites": 0, "pronto": 0}

static func colher(s: Dictionary) -> void:
	s.residuos = mini(CAP, int(s.residuos) + 1)

static func noite(s: Dictionary, alimentadas: int) -> void:
	s.cama = mini(CAP, int(s.cama) + maxi(0, alimentadas) / 2)
	if int(s.noites) > 0:
		s.noites -= 1
		if int(s.noites) == 0:
			s.pronto = RENDIMENTO

static func pode_iniciar(s: Dictionary) -> bool:
	return int(s.cama) >= CUSTO and int(s.residuos) >= CUSTO and int(s.noites) == 0 and int(s.pronto) == 0

static func iniciar(s: Dictionary) -> bool:
	if not pode_iniciar(s):
		return false
	s.cama -= CUSTO
	s.residuos -= CUSTO
	s.noites = NOITES
	return true

static func recolher(s: Dictionary) -> int:
	var qtd: int = int(s.pronto)
	s.pronto = 0
	return qtd

static func _inteiro(v: Variant, limite: int) -> bool:
	if not (v is int or v is float):
		return false
	var n: float = float(v)
	return is_finite(n) and n == floorf(n) and n >= 0.0 and n <= float(limite)

static func validar(s: Variant) -> String:
	if not s is Dictionary or s.size() != 4:
		return "compostagem: estado invalido"
	for k in ["cama", "residuos", "noites", "pronto"]:
		if not s.has(k):
			return "compostagem: campo ausente"
	if not _inteiro(s.cama, CAP) or not _inteiro(s.residuos, CAP) or not _inteiro(s.noites, NOITES) or not _inteiro(s.pronto, RENDIMENTO):
		return "compostagem: valor invalido"
	if int(s.pronto) not in [0, RENDIMENTO] or (int(s.pronto) > 0 and int(s.noites) > 0):
		return "compostagem: lote impossivel"
	return ""

static func carregar(s: Dictionary) -> Dictionary:
	return {"cama": int(s.cama), "residuos": int(s.residuos), "noites": int(s.noites), "pronto": int(s.pronto)}
