extends RefCounted
## MM17-H1 | Pecuaria de zebus leiteiros (animal de fazenda malgaxe): comprar por encomenda na mercearia, alimentar, escovar (afeto) e ordenhar.
## Sem abate, sem dano, sem doenca letal: o animal nunca morre; descuido so reduz afeto e producao. Estado puro (Array de Dictionary) manipulado por FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const VAGAS_CELEIRO: int = 2                       # baias do celeiro pronto
const RACAO_POR_ZEBU: int = 2                      # por dia
const AFETO_MAX: int = 10
const AFETO_GENEROSA: int = 8                      # vínculo mínimo para benefício de produção
const LEITE_MAX: int = 2                           # lotes de produção regular armazenados
const BEM_ESTAR_INICIAL: int = 60
const BEM_ESTAR_BONUS: int = 75
const NOMES := ["Mimosa", "Baunilha", "Tamarindo", "Pitanga"]

static func vagas(obras: Dictionary) -> int:
	return VAGAS_CELEIRO if ObrasProp.pronta(obras, "celeiro") else 0

static func novo(id: int, dia: int, manejo: bool = false) -> Dictionary:
	var z: Dictionary = {"id": id, "afeto": 0, "alim": dia, "carinho": -1, "leite": 0}
	if manejo:
		ativar_manejo(z)
	return z

## Migração de registros de carreiras existentes: mantém o rendimento
## que já poderia ser recolhido, sem fabricar novos lotes de produção.
static func ativar_manejo(z: Dictionary) -> void:
	if z.has("bem_estar"):
		return
	z.bem_estar = BEM_ESTAR_INICIAL
	z.leite_extra = 1 if int(z.leite) > 0 and int(z.afeto) >= AFETO_GENEROSA else 0

static func manejo_ativo(rebanho: Array) -> bool:
	for z in rebanho:
		if z.has("bem_estar") or z.has("leite_extra"):
			return true
	return false

static func nome(id: int) -> String:
	return String(NOMES[id % NOMES.size()])

static func alimentada(z: Dictionary, dia: int) -> bool:
	return int(z.alim) == dia

static func pode_escovar(z: Dictionary, dia: int) -> bool:
	return int(z.carinho) != dia

static func alimentar(z: Dictionary, dia: int) -> void:
	z.alim = dia

static func escovar(z: Dictionary, dia: int) -> bool:
	if not pode_escovar(z, dia):
		return false
	z.carinho = dia
	z.afeto = mini(int(z.afeto) + 1, AFETO_MAX)
	return true

## Uma regra para ficha, ação contextual e ordenha.
static func rendimento(z: Dictionary) -> int:
	var n: int = int(z.leite)
	if n <= 0:
		return 0
	if z.has("leite_extra"):
		return n + int(z.leite_extra)
	return n + (1 if int(z.afeto) >= AFETO_GENEROSA else 0)

static func ordenhar(z: Dictionary) -> int:
	var n: int = rendimento(z)
	z.leite = 0
	if z.has("leite_extra"):
		z.leite_extra = 0
	return n

## Atualiza bem-estar e fixa a quantidade extra NO MOMENTO da produção.
## Alimentar sempre permite o lote básico. Cuidado consistente dá benefício
## opcional, sem bloquear a recuperação nem matar animais.
static func noite(rebanho: Array, dia: int, manejo: bool = false) -> Dictionary:
	var prod: int = 0
	var fome: int = 0
	var extra: int = 0
	for z in rebanho:
		if manejo:
			ativar_manejo(z)
		var alimentou: bool = alimentada(z, dia)
		if z.has("bem_estar"):
			var delta: int = 4 if alimentou else -12
			if alimentou and int(z.carinho) == dia:
				delta += 2
			z.bem_estar = clampi(int(z.bem_estar) + delta, 0, 100)
		if alimentou:
			if int(z.leite) < LEITE_MAX:
				z.leite = int(z.leite) + 1
				prod += 1
				if z.has("leite_extra") and int(z.afeto) >= AFETO_GENEROSA and int(z.bem_estar) >= BEM_ESTAR_BONUS:
					z.leite_extra = int(z.leite_extra) + 1
					extra += 1
		else:
			z.afeto = maxi(int(z.afeto) - 1, 0)
			fome += 1
	return {"leite": prod, "extra": extra, "fome": fome}

## Simula a noite num clone: a UI nunca altera o animal ao consultar.
static func previsao(z: Dictionary, dia: int, manejo: bool) -> Dictionary:
	var copia: Dictionary = z.duplicate(true)
	var r: Dictionary = noite([copia], dia, manejo)
	return {"novo_leite": int(r.leite) + int(r.extra),
		"bem_estar": int(copia.get("bem_estar", -1))}

## O silo (ração estocada) alimenta a baia de manha, depois do bando. Retorna zebus alimentadas.
static func silo_amanhecer(rebanho: Array, silo: int, dia: int, alternar: bool = false) -> Dictionary:
	var n: int = 0
	var gasto: int = 0
	for i in range(rebanho.size()):
		var indice: int = posmod(i + dia - 1, rebanho.size()) if alternar else i
		var z: Dictionary = rebanho[indice]
		if int(z.alim) == dia or silo - gasto < RACAO_POR_ZEBU:
			continue
		gasto += RACAO_POR_ZEBU
		z.alim = dia
		n += 1
	return {"n": n, "gasto": gasto}

static func validar(d: Variant, dia: int, vagas_celeiro: int, manejo: bool = false) -> String:
	if not d is Array:
		return "gado invalido"
	if d.size() > VAGAS_CELEIRO or (vagas_celeiro > 0 and d.size() > vagas_celeiro):
		return "gado acima das baias"
	if d.size() > 0 and vagas_celeiro <= 0:
		return "gado sem celeiro"
	if manejo and d.is_empty():
		return "manejo sem gado"
	var vistos: Dictionary = {}
	for z in d:
		if not z is Dictionary:
			return "zebu invalido"
		for k in ["id", "afeto", "alim", "carinho", "leite"]:
			if not z.has(k) or not (z[k] is int or z[k] is float):
				return "zebu sem campo " + k
			if not is_finite(float(z[k])) or float(z[k]) != floorf(float(z[k])):
				return "zebu com valor nao inteiro " + k
		if int(z.id) < 0 or int(z.id) >= VAGAS_CELEIRO or vistos.has(int(z.id)):
			return "zebu com id invalido"
		vistos[int(z.id)] = true
		if int(z.afeto) < 0 or int(z.afeto) > AFETO_MAX or int(z.leite) < 0 or int(z.leite) > LEITE_MAX:
			return "zebu fora de faixa"
		if int(z.alim) < -1 or int(z.carinho) < -1 or int(z.alim) > dia or int(z.carinho) > dia:
			return "zebu com data invalida"
		if manejo:
			if not _inteiro(z.get("bem_estar"), 0, 100) or not _inteiro(z.get("leite_extra"), 0, int(z.leite)):
				return "manejo de zebu inválido"
		elif z.has("bem_estar") or z.has("leite_extra"):
			return "manejo de zebu em save antigo"
	return ""

static func _inteiro(v: Variant, lo: int, hi: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= lo and float(v) <= hi

static func normalizar(d: Array) -> Array:
	var r: Array = []
	for z in d:
		var a: Dictionary = {"id": int(z.id), "afeto": int(z.afeto), "alim": int(z.alim), "carinho": int(z.carinho), "leite": int(z.leite)}
		if z.has("bem_estar"):
			a.bem_estar = int(z.bem_estar)
			a.leite_extra = int(z.leite_extra)
		r.append(a)
	return r
